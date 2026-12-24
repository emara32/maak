<?php

namespace App\Services;

use App\Enums\DocumentType;
use App\Enums\DriverStatus;
use App\Enums\ReviewStatus;
use App\Exceptions\ApiError;
use App\Models\Driver;
use Illuminate\Support\Facades\DB;

class ShiftService
{
    public function goOnline(Driver $driver, float $latitude, float $longitude): void
    {
        if ($driver->status !== DriverStatus::Approved) {
            throw new ApiError('not_approved', 'Your account is not approved yet.', 403);
        }
        if ($driver->activeVehicle?->status !== ReviewStatus::Approved) {
            throw new ApiError('no_vehicle', 'You need an approved vehicle to go online.', 403);
        }
        if (self::missingDocuments($driver, true) !== []) {
            throw new ApiError('documents_expired', 'Update your documents before you go online.', 403);
        }

        DB::transaction(function () use ($driver, $latitude, $longitude) {
            $driver = Driver::lockForUpdate()->findOrFail($driver->id);
            if (! $driver->is_online) {
                $driver->shifts()->create(['started_at' => now()]);
            }
            $driver->update(['is_online' => true, 'latitude' => $latitude, 'longitude' => $longitude, 'located_at' => now()]);
        });
        $driver->refresh();
    }

    public function goOffline(Driver $driver): void
    {
        DB::transaction(function () use ($driver) {
            $driver->shifts()->whereNull('ended_at')->update(['ended_at' => now()]);
            $driver->update(['is_online' => false]);
        });
    }

    /**
     * The required documents that have no usable copy.
     * A copy under review still counts while the driver fills the form, but not for going online.
     *
     * @return list<string>
     */
    public static function missingDocuments(Driver $driver, bool $mustBeApproved = false): array
    {
        $allowed = $mustBeApproved ? [ReviewStatus::Approved] : [ReviewStatus::Approved, ReviewStatus::Pending];
        $usable = $driver->documents()->whereIn('status', $allowed)
            ->where(fn ($q) => $q->whereNull('expires_on')->orWhere('expires_on', '>=', today()))
            ->get()->pluck('type.value')->unique()->all();

        return array_values(array_diff(array_column(DocumentType::cases(), 'value'), $usable));
    }
}
