<?php

namespace App\Http\Controllers\Api\Driver;

use App\Enums\DocumentType;
use App\Enums\ReviewStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\DocumentResource;
use App\Http\Resources\VehicleResource;
use App\Models\Document;
use App\Models\Vehicle;
use App\Models\VehicleFeature;
use App\Models\VehicleType;
use App\Support\Uploads;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class VehicleController extends Controller
{
    // A change to any of these needs a new review.
    private const REVIEWED = ['vehicle_type_id', 'make_model', 'model_year', 'plate_number', 'passenger_seats', 'wheelchair_places', 'accepts_manual_wheelchair', 'accepts_folding_wheelchair', 'accepts_electric_wheelchair', 'wheelchair_entry', 'ramp_width_cm', 'ramp_max_weight_kg'];

    public function index(): JsonResponse
    {
        return $this->data(VehicleResource::collection($this->driver()->vehicles()->with(['type', 'features', 'photos'])->get()));
    }

    public function store(Request $request): JsonResponse
    {
        $driver = $this->driver();
        $input = $this->input($request, null);
        $vehicle = DB::transaction(function () use ($driver, $input) {
            $vehicle = $driver->vehicles()->create($input['vehicle'] + ['is_active' => ! $driver->vehicles()->exists()]);
            $vehicle->features()->sync($input['features'] ?? []);

            return $vehicle;
        });

        return $this->data(VehicleResource::make($vehicle->fresh()), 201);
    }

    public function update(Request $request, int $vehicle): JsonResponse
    {
        $vehicle = $this->driver()->vehicles()->findOrFail($vehicle);
        $input = $this->input($request, $vehicle);
        DB::transaction(function () use ($vehicle, $input) {
            $vehicle->fill($input['vehicle']);
            if ($vehicle->isDirty(self::REVIEWED) && $vehicle->status !== ReviewStatus::Pending) {
                $this->notWhileDriving();
                $vehicle->status = ReviewStatus::Pending;
            }
            $vehicle->save();
            if ($input['features'] !== null) {
                // Features that stay keep their approval. New ones wait for review.
                $vehicle->features()->sync($input['features']);
            }
        });

        return $this->data(VehicleResource::make($vehicle->fresh()));
    }

    public function activate(int $vehicle): JsonResponse
    {
        $vehicle = $this->driver()->vehicles()->findOrFail($vehicle);
        $this->notWhileDriving();
        if ($vehicle->status !== ReviewStatus::Approved) {
            throw new ApiError('not_approved', 'This vehicle is not approved yet.', 409);
        }
        DB::transaction(function () use ($vehicle) {
            $this->driver()->vehicles()->update(['is_active' => false]);
            $this->driver()->vehicles()->whereKey($vehicle->id)->update(['is_active' => true]);
        });

        return $this->index();
    }

    /** Turns a feature off when it stops working, and on again after the repair. */
    public function feature(Request $request, int $vehicle, string $feature): JsonResponse
    {
        $vehicle = $this->driver()->vehicles()->findOrFail($vehicle);
        $row = $vehicle->features()->where('key', $feature)->firstOrFail();
        $vehicle->features()->updateExistingPivot($row->id, ['is_enabled' => $request->validate(['is_enabled' => ['required', 'boolean']])['is_enabled']]);

        return $this->data(VehicleResource::make($vehicle->fresh()));
    }

    public function photo(Request $request, int $vehicle): JsonResponse
    {
        $vehicle = $this->driver()->vehicles()->findOrFail($vehicle);
        $input = $request->validate(['position' => ['required', 'in:front,side,interior,ramp'], 'photo' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:10240']]);
        $vehicle->photos()->where('position', $input['position'])->where('status', ReviewStatus::Pending)->delete();
        $vehicle->photos()->create(['position' => $input['position'], 'path' => $request->file('photo')->store('vehicles', 'local')]);

        return $this->data(VehicleResource::make($vehicle->fresh()), 201);
    }

    public function services(int $vehicle): JsonResponse
    {
        $rows = $this->driver()->vehicles()->findOrFail($vehicle)->services()->latest('id')->get()->map(fn ($row) => $this->service($row));

        return $this->data(['coming_up' => $rows->whereNull('done_on')->values(), 'history' => $rows->whereNotNull('done_on')->values()]);
    }

    public function saveService(Request $request, int $vehicle, ?int $service = null): JsonResponse
    {
        $vehicle = $this->driver()->vehicles()->findOrFail($vehicle);
        $input = $request->validate([
            'kind' => [$service ? 'sometimes' : 'required', 'in:oil_change,tire_check,brake_check,other'],
            'note' => ['nullable', 'string', 'max:255'],
            'due_at_km' => ['nullable', 'integer', 'between:0,4000000'],
            'due_on' => ['nullable', 'date'],
            'done_at_km' => ['nullable', 'integer', 'between:0,4000000'],
            'done_on' => ['nullable', 'date', 'before_or_equal:tomorrow'],
        ]);
        $row = $service ? $vehicle->services()->findOrFail($service) : $vehicle->services()->make();
        $row->fill($input)->save();

        return $this->data($this->service($row), $service ? 200 : 201);
    }

    public function deleteService(int $vehicle, int $service): JsonResponse
    {
        $this->driver()->vehicles()->findOrFail($vehicle)->services()->findOrFail($service)->delete();

        return $this->done();
    }

    /** The newest copy of each document. */
    public function documents(): JsonResponse
    {
        return $this->data(DocumentResource::collection($this->driver()->documents()->latest('id')->get()
            ->unique(fn (Document $row) => $row->type->value.'-'.$row->vehicle_id)->values()));
    }

    public function uploadDocument(Request $request): JsonResponse
    {
        $input = $request->validate([
            'type' => ['required', Rule::enum(DocumentType::class)],
            'front' => ['required', ...Uploads::DOCUMENT],
            'back' => ['nullable', ...Uploads::DOCUMENT],
            'vehicle_id' => ['nullable', 'required_if:type,vehicle_registration,ramp_inspection,insurance', 'integer'],
            'issued_on' => ['nullable', 'date', 'before_or_equal:today'],
            'expires_on' => ['nullable', 'required_unless:type,profile_photo', 'date', 'after:today'],
        ]);
        $driver = $this->driver();
        $vehicle = isset($input['vehicle_id']) ? $driver->vehicles()->findOrFail($input['vehicle_id']) : null;
        $row = $driver->documents()->create([
            'type' => $input['type'], 'vehicle_id' => $vehicle?->id, 'issued_on' => $input['issued_on'] ?? null, 'expires_on' => $input['expires_on'] ?? null,
            'front_path' => $request->file('front')->store('documents', 'local'), 'back_path' => $request->file('back')?->store('documents', 'local'),
        ]);

        return $this->data(DocumentResource::make($row->fresh()), 201);
    }

    /** @return array{vehicle: array, features: ?array} */
    private function input(Request $request, ?Vehicle $vehicle): array
    {
        $need = $vehicle ? 'sometimes' : 'required';
        $input = $request->validate([
            'type' => [$need, Rule::exists('vehicle_types', 'key')->where('is_active', true)],
            'make_model' => [$need, 'string', 'max:100'],
            'model_year' => [$need, 'integer', 'between:1990,'.(now()->year + 1)],
            'color' => [$need, 'string', 'max:30'],
            'plate_number' => [$need, 'string', 'max:20', Rule::unique('vehicles')->ignore($vehicle?->id)],
            'passenger_seats' => ['sometimes', 'integer', 'between:1,20'],
            'odometer_km' => ['nullable', 'integer', 'between:0,4000000'],
            'wheelchair_places' => ['sometimes', 'integer', 'between:0,6'],
            'accepts_manual_wheelchair' => ['sometimes', 'boolean'],
            'accepts_folding_wheelchair' => ['sometimes', 'boolean'],
            'accepts_electric_wheelchair' => ['sometimes', 'boolean'],
            'wheelchair_entry' => ['nullable', 'in:rear,side'],
            'ramp_width_cm' => ['nullable', 'integer', 'between:40,200'],
            'ramp_max_weight_kg' => ['nullable', 'integer', 'between:50,1000'],
            'features' => ['sometimes', 'array'],
            'features.*' => ['exists:vehicle_features,key'],
        ]);
        $features = array_key_exists('features', $input) ? VehicleFeature::whereIn('key', $input['features'])->pluck('id')->all() : null;
        if (isset($input['type'])) {
            $input['vehicle_type_id'] = VehicleType::firstWhere('key', $input['type'])->id;
        }
        unset($input['features'], $input['type']);

        return ['vehicle' => $input, 'features' => $features];
    }

    private function notWhileDriving(): void
    {
        if ($this->driver()->trips()->active()->exists()) {
            throw new ApiError('already_on_trip', 'Finish your current trip first.', 409);
        }
    }

    private function service(object $row): array
    {
        return ['id' => $row->id, 'kind' => $row->kind, 'note' => $row->note, 'due_at_km' => $row->due_at_km, 'due_on' => $row->due_on?->toDateString(), 'done_at_km' => $row->done_at_km, 'done_on' => $row->done_on?->toDateString()];
    }
}
