<?php

namespace App\Models;

use App\Enums\DriverStatus;
use App\Enums\ReviewStatus;
use App\Enums\TripStatus;
use App\Enums\UserStatus;
use App\Models\Concerns\HasNumber;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

class Driver extends Model
{
    use HasNumber, SoftDeletes;

    protected $fillable = [
        'user_id',
        'submitted_at',
        'national_id',
        'bio',
        'training_completed_at',
        'training_expires_on',
        'is_online',
        'latitude',
        'longitude',
        'located_at',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'status' => 'draft',
        'is_online' => false,
        'rating_count' => 0,
        'trips_count' => 0,
    ];

    protected $hidden = ['national_id', 'national_id_hash'];

    protected function casts(): array
    {
        return [
            'status' => DriverStatus::class,
            'submitted_at' => 'datetime',
            'approved_at' => 'datetime',
            'on_hold_since' => 'datetime',
            'national_id' => 'encrypted',
            'training_completed_at' => 'datetime',
            'training_expires_on' => 'date',
            'is_online' => 'boolean',
            'latitude' => 'decimal:7',
            'longitude' => 'decimal:7',
            'located_at' => 'datetime',
            'rating_average' => 'decimal:2',
            'rating_count' => 'integer',
            'trips_count' => 'integer',
            'acceptance_rate' => 'decimal:2',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    public function settings(): HasOne
    {
        return $this->hasOne(DriverSetting::class);
    }

    public function wallet(): HasOne
    {
        return $this->hasOne(Wallet::class);
    }

    public function languages(): HasMany
    {
        return $this->hasMany(DriverLanguage::class);
    }

    public function vehicles(): HasMany
    {
        return $this->hasMany(Vehicle::class);
    }

    public function activeVehicle(): HasOne
    {
        return $this->hasOne(Vehicle::class)->where('is_active', true);
    }

    public function documents(): HasMany
    {
        return $this->hasMany(Document::class);
    }

    public function workingHours(): HasMany
    {
        return $this->hasMany(DriverWorkingHour::class);
    }

    public function shifts(): HasMany
    {
        return $this->hasMany(DriverShift::class);
    }

    public function serviceAreas(): BelongsToMany
    {
        return $this->belongsToMany(ServiceArea::class, 'driver_service_area');
    }

    public function trips(): HasMany
    {
        return $this->hasMany(Trip::class);
    }

    public function offers(): HasMany
    {
        return $this->hasMany(TripOffer::class);
    }

    public function payoutAccounts(): HasMany
    {
        return $this->hasMany(PayoutAccount::class);
    }

    public function payouts(): HasMany
    {
        return $this->hasMany(Payout::class);
    }

    protected function makeNumber(): string
    {
        return sprintf('DRV-%05d', 20000 + $this->id);
    }

    protected static function booted(): void
    {
        static::saving(function (Driver $driver) {
            if ($driver->isDirty('national_id')) {
                $driver->national_id_hash = $driver->national_id === null
                    ? null
                    : self::hashNationalId($driver->national_id);
            }
        });
    }

    /** Finds a driver by national ID without reading the encrypted column. */
    public static function hashNationalId(string $id): string
    {
        return hash_hmac('sha256', preg_replace('/\D/', '', $id), config('app.key'));
    }

    /** Approved drivers who are online now. */
    public function scopeAvailable(Builder $query): void
    {
        $query->where('status', DriverStatus::Approved)->where('is_online', true)
            ->whereHas('user', fn (Builder $user) => $user->where('status', UserStatus::Active))
            ->whereDoesntHave('trips', fn (Builder $trip) => $trip->whereIn('status', TripStatus::active()));
    }

    /** Drivers whose active vehicle has every feature that the trip needs. */
    public function scopeSuitableFor(Builder $query, Trip $trip): void
    {
        $needed = $trip->accessibilityOptions()->whereNotNull('vehicle_feature_id')->pluck('vehicle_feature_id')->unique();

        $query->whereHas('activeVehicle', function (Builder $vehicle) use ($needed) {
            $vehicle->where('status', ReviewStatus::Approved);
            foreach ($needed as $feature) {
                $vehicle->whereHas('features', fn (Builder $q) => $q
                    ->where('vehicle_features.id', $feature)
                    ->where('vehicle_vehicle_feature.is_enabled', true)
                    ->where('vehicle_vehicle_feature.status', ReviewStatus::Approved)
                    ->where(fn (Builder $date) => $date
                        ->whereNull('vehicle_vehicle_feature.approved_until')
                        ->orWhere('vehicle_vehicle_feature.approved_until', '>=', today())));
            }
        });
    }
}
