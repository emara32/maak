<?php

namespace App\Http\Controllers\Api\Staff;

use App\Enums\DriverStatus;
use App\Enums\NotificationTopic;
use App\Enums\ReviewStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\DocumentResource;
use App\Http\Resources\DriverResource;
use App\Http\Resources\PayoutAccountResource;
use App\Http\Resources\VehicleResource;
use App\Models\Document;
use App\Models\Driver;
use App\Models\PayoutAccount;
use App\Models\Vehicle;
use App\Models\VehicleFeature;
use App\Services\Notifier;
use App\Services\ShiftService;
use App\Services\StaffLog;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/** Drivers, vehicles, documents and payout accounts that wait for approval. */
class ReviewController extends Controller
{
    public function __construct(private Notifier $notifier, private StaffLog $log) {}

    public function drivers(Request $request): JsonResponse
    {
        $input = $request->validate(['status' => ['nullable', Rule::enum(DriverStatus::class)], 'search' => ['nullable', 'string', 'max:100']]);
        $page = Driver::with('user')->when($input['status'] ?? null, fn ($q, $status) => $q->where('status', $status))
            ->when($input['search'] ?? null, fn ($q, $text) => $q->where(fn ($q) => $q->where('number', $text)->orWhereHas('user', fn ($u) => $u->where('name', 'like', '%'.addcslashes($text, '%_\\').'%')->orWhere('phone', $text))))
            ->orderBy('submitted_at')->paginate($this->perPage());

        return response()->json([
            'data' => collect($page->items())->map(fn (Driver $driver) => ['id' => $driver->id, 'number' => $driver->number, 'name' => $driver->user->name, 'phone' => $driver->user->phone, 'status' => $driver->status, 'submitted_at' => $driver->submitted_at]),
            'meta' => ['current_page' => $page->currentPage(), 'last_page' => $page->lastPage(), 'total' => $page->total()],
        ]);
    }

    public function showDriver(Driver $driver): JsonResponse
    {
        $this->log->write('driver.viewed', $driver);

        return $this->data([
            'driver' => DriverResource::make($driver), 'person' => $driver->user->only(['id', 'name', 'phone', 'email']), 'national_id' => $driver->national_id,
            'vehicles' => VehicleResource::collection($driver->vehicles), 'documents' => DocumentResource::collection($driver->documents()->latest('id')->get()),
            'payout_accounts' => PayoutAccountResource::collection($driver->payoutAccounts),
        ]);
    }

    public function setDriver(Request $request, Driver $driver, ShiftService $shifts): JsonResponse
    {
        $input = $request->validate(['status' => ['required', 'in:approved,rejected,on_hold'], 'reason' => ['nullable', 'required_unless:status,approved', 'string', 'max:255']]);
        $status = DriverStatus::from($input['status']);
        if ($status === DriverStatus::Approved) {
            $ready = ShiftService::missingDocuments($driver, true) === [] && $driver->vehicles()->where('status', ReviewStatus::Approved)->exists();
            if (! $ready) {
                throw new ApiError('review_unfinished', 'Approve a vehicle and all documents first.', 409);
            }
        }
        DB::transaction(function () use ($driver, $status, $input, $shifts) {
            $driver->forceFill([
                'status' => $status, 'status_reason' => $input['reason'] ?? null,
                'approved_at' => $status === DriverStatus::Approved ? ($driver->approved_at ?? now()) : $driver->approved_at,
                'on_hold_since' => $status === DriverStatus::OnHold ? now() : null,
            ])->save();
            if ($status !== DriverStatus::Approved) {
                $shifts->goOffline($driver);
            }
            $this->log->write('driver.'.$status->value, $driver, ['reason' => $input['reason'] ?? null]);
        });
        [$title, $body] = match ($status) {
            DriverStatus::Approved => ['You are approved', 'You can go online and take rides now.'],
            DriverStatus::Rejected => ['Your application needs changes', ':reason'],
            default => ['Your account is on hold', ':reason'],
        };
        $this->notifier->send($driver->user, NotificationTopic::Verification, 'account', $title, $body, ['reason' => $input['reason'] ?? '']);

        return $this->data(DriverResource::make($driver->fresh()));
    }

    public function documents(Request $request): JsonResponse
    {
        $status = $request->validate(['status' => ['nullable', 'in:pending,approved,rejected']])['status'] ?? 'pending';
        $page = Document::where('status', $status)->with('driver.user')->oldest('id')->paginate($this->perPage());

        return response()->json([
            'data' => collect($page->items())->map(fn (Document $row) => DocumentResource::make($row)->resolve() + ['driver' => ['id' => $row->driver_id, 'number' => $row->driver->number, 'name' => $row->driver->user->name]]),
            'meta' => ['current_page' => $page->currentPage(), 'last_page' => $page->lastPage(), 'total' => $page->total()],
        ]);
    }

    public function setDocument(Request $request, Document $document): JsonResponse
    {
        $input = $request->validate(['status' => ['required', 'in:approved,rejected'], 'reason' => ['nullable', 'required_if:status,rejected', 'string', 'max:255'], 'expires_on' => ['nullable', 'date', 'after:today']]);
        $document->forceFill([
            'status' => $input['status'], 'rejection_reason' => $input['status'] === 'rejected' ? $input['reason'] : null,
            'expires_on' => $input['expires_on'] ?? $document->expires_on, 'reviewed_by' => $this->me()->id, 'reviewed_at' => now(),
        ])->save();
        $this->log->write('document.'.$input['status'], $document, ['reason' => $input['reason'] ?? null]);
        if ($input['status'] === 'rejected') {
            $this->notifier->send($document->driver->user, NotificationTopic::Verification, 'account', 'A document needs to be uploaded again', ':reason', ['reason' => $input['reason']]);
        }

        return $this->data(DocumentResource::make($document));
    }

    /** Approves the vehicle and each of its features. */
    public function setVehicle(Request $request, Vehicle $vehicle): JsonResponse
    {
        $input = $request->validate([
            'status' => ['required', 'in:approved,rejected'],
            'features' => ['nullable', 'array'],
            'features.*.key' => ['required', 'exists:vehicle_features,key'],
            'features.*.status' => ['required', 'in:approved,rejected'],
            'features.*.approved_until' => ['nullable', 'date', 'after:today'],
        ]);
        DB::transaction(function () use ($vehicle, $input) {
            $vehicle->forceFill(['status' => $input['status']])->save();
            $vehicle->photos()->where('status', ReviewStatus::Pending)->update(['status' => $input['status']]);
            foreach ($input['features'] ?? [] as $row) {
                $vehicle->features()->updateExistingPivot(VehicleFeature::firstWhere('key', $row['key'])->id, ['status' => $row['status'], 'approved_until' => $row['approved_until'] ?? null]);
            }
            $this->log->write('vehicle.'.$input['status'], $vehicle, ['features' => $input['features'] ?? []]);
        });

        return $this->data(VehicleResource::make($vehicle->fresh()));
    }

    public function setPayoutAccount(Request $request, PayoutAccount $account): JsonResponse
    {
        $status = $request->validate(['status' => ['required', 'in:approved,rejected']])['status'];
        $account->forceFill(['status' => $status, 'verified_at' => $status === 'approved' ? now() : null])->save();
        $this->log->write('payout_account.'.$status, $account);

        return $this->data(PayoutAccountResource::make($account));
    }
}
