<?php

namespace App\Http\Controllers\Api\Driver;

use App\Enums\DriverStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\DriverResource;
use App\Http\Resources\ServiceAreaResource;
use App\Models\Driver;
use App\Models\ServiceArea;
use App\Services\ShiftService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ProfileController extends Controller
{
    /** The first step of becoming a driver. */
    public function store(Request $request): JsonResponse
    {
        if ($this->me()->driver) {
            throw new ApiError('already_a_driver', 'You already have a driver profile.', 409);
        }
        $input = $request->validate($this->rules(true));
        $this->uniqueId($input['national_id'], null);
        $driver = DB::transaction(function () use ($input) {
            $driver = Driver::create(['user_id' => $this->me()->id, 'national_id' => $input['national_id'], 'bio' => $input['bio'] ?? null]);
            $driver->settings()->create();
            $driver->wallet()->create();
            $driver->languages()->createMany(array_map(fn ($language) => ['language' => $language], $input['languages'] ?? ['arabic']));

            return $driver;
        });

        return $this->data(DriverResource::make($driver->fresh()), 201);
    }

    public function show(): JsonResponse
    {
        return $this->data(DriverResource::make($this->driver()));
    }

    public function update(Request $request): JsonResponse
    {
        $driver = $this->driver();
        $input = $request->validate($this->rules(false));
        if (isset($input['national_id'])) {
            if (! in_array($driver->status, [DriverStatus::Draft, DriverStatus::Rejected], true)) {
                throw new ApiError('locked', 'Contact support to change your national ID.', 409);
            }
            $this->uniqueId($input['national_id'], $driver->id);
        }
        DB::transaction(function () use ($driver, $input) {
            $driver->update(collect($input)->only(['national_id', 'bio'])->all());
            if (isset($input['languages'])) {
                $driver->languages()->delete();
                $driver->languages()->createMany(array_map(fn ($language) => ['language' => $language], $input['languages']));
            }
        });

        return $this->data(DriverResource::make($driver->fresh()));
    }

    /** Sends the finished form to the review team. */
    public function submit(): JsonResponse
    {
        $driver = $this->driver();
        if (! in_array($driver->status, [DriverStatus::Draft, DriverStatus::Rejected], true)) {
            throw new ApiError('already_sent', 'You already sent your documents.', 409);
        }
        $missing = ShiftService::missingDocuments($driver);
        if (! $driver->national_id || ! $driver->vehicles()->exists() || $missing !== []) {
            return response()->json(['message' => __('Add your ID number, vehicle and all documents first.'), 'error' => 'form_incomplete', 'missing_documents' => $missing, 'has_vehicle' => $driver->vehicles()->exists()], 422);
        }
        $driver->forceFill(['status' => DriverStatus::Pending, 'status_reason' => null, 'submitted_at' => now()])->save();

        return $this->show();
    }

    public function finishTraining(): JsonResponse
    {
        $this->driver()->update(['training_completed_at' => now(), 'training_expires_on' => today()->addYear()]);

        return $this->show();
    }

    public function settings(Request $request): JsonResponse
    {
        $settings = $this->driver()->settings()->firstOrCreate();
        if ($request->isMethod('patch')) {
            $flags = array_keys(array_filter($settings->getCasts(), fn ($cast) => $cast === 'boolean'));
            $settings->update($request->validate([
                'max_pickup_km' => ['sometimes', 'integer', 'between:1,20'],
                'payout_frequency' => ['sometimes', 'in:daily,weekly,off'],
                'daily_goal' => ['sometimes', 'nullable', 'numeric', 'between:0,100000'],
                'map_app' => ['sometimes', 'in:maak,phone'],
                'route_type' => ['sometimes', 'in:fastest,shortest'],
                'request_volume' => ['sometimes', 'in:normal,loud,loudest'],
                ...array_fill_keys($flags, ['sometimes', 'boolean']),
            ]));
            $fresh = $settings->fresh();
            if (! $fresh->accepts_cash && ! $fresh->accepts_card && ! $fresh->accepts_wallet) {
                $settings->update(['accepts_cash' => true]);
            }
        }

        return $this->data(collect($settings->fresh())->except(['id', 'driver_id', 'created_at', 'updated_at']));
    }

    public function hours(Request $request): JsonResponse
    {
        if ($request->isMethod('put')) {
            $input = $request->validate([
                'days' => ['required', 'array', 'max:7'],
                'days.*.weekday' => ['required', 'integer', 'between:0,6', 'distinct'],
                'days.*.is_working' => ['required', 'boolean'],
                'days.*.starts_at' => ['nullable', 'required_if:days.*.is_working,true', 'date_format:H:i'],
                'days.*.ends_at' => ['nullable', 'required_if:days.*.is_working,true', 'date_format:H:i', 'different:days.*.starts_at'],
            ]);
            foreach ($input['days'] as $day) {
                $this->driver()->workingHours()->updateOrCreate(['weekday' => $day['weekday']], ['is_working' => $day['is_working'], 'starts_at' => $day['starts_at'] ?? null, 'ends_at' => $day['ends_at'] ?? null]);
            }
        }

        return $this->data($this->driver()->workingHours()->orderBy('weekday')->get()->map(fn ($day) => [
            'weekday' => $day->weekday, 'is_working' => $day->is_working,
            'starts_at' => $day->starts_at ? substr($day->starts_at, 0, 5) : null, 'ends_at' => $day->ends_at ? substr($day->ends_at, 0, 5) : null,
        ]));
    }

    public function areas(Request $request): JsonResponse
    {
        $ids = $request->validate(['area_ids' => ['present', 'array', 'max:20'], 'area_ids.*' => ['integer', 'exists:service_areas,id']])['area_ids'];
        $this->driver()->serviceAreas()->sync($ids);

        return $this->data(ServiceAreaResource::collection($this->driver()->serviceAreas()->get()));
    }

    /** Where many passengers are waiting now. */
    public function demand(): JsonResponse
    {
        return $this->data(ServiceAreaResource::collection(ServiceArea::where('is_active', true)->get()));
    }

    private function rules(bool $new): array
    {
        return [
            'national_id' => [$new ? 'required' : 'sometimes', 'digits:14'],
            'bio' => ['nullable', 'string', 'max:500'],
            'languages' => ['sometimes', 'array', 'min:1'],
            'languages.*' => ['in:arabic,english,sign_language', 'distinct'],
        ];
    }

    private function uniqueId(string $id, ?int $except): void
    {
        if (Driver::withTrashed()->where('national_id_hash', Driver::hashNationalId($id))->when($except, fn ($q) => $q->whereKeyNot($except))->exists()) {
            throw new ApiError('id_used', 'This national ID is already used by another account.', 409);
        }
    }
}
