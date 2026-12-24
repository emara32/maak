<?php

namespace App\Models;

use App\Enums\PaymentType;
use App\Enums\TripStatus;
use App\Exceptions\ApiError;
use App\Models\Concerns\HasNumber;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Facades\DB;

class Trip extends Model
{
    use HasNumber;

    protected $fillable = [
        'passenger_id',
        'booked_by_id',
        'driver_id',
        'vehicle_id',
        'vehicle_type_id',
        'scheduled_at',
        'pickup_name',
        'pickup_address',
        'pickup_latitude',
        'pickup_longitude',
        'dropoff_name',
        'dropoff_address',
        'dropoff_latitude',
        'dropoff_longitude',
        'instructions',
        'with_companion',
        'with_caregiver',
        'estimated_km',
        'estimated_minutes',
        'estimated_fare',
        'actual_km',
        'actual_minutes',
        'eta_at',
        'payment_type',
        'payment_method_id',
        'tip',
        'cancellation_reason_id',
        'cancellation_note',
        'driver_reminder_at',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'status' => 'searching',
        'with_companion' => false,
        'with_caregiver' => false,
        'payment_type' => 'cash',
        'accessibility_fee' => '0.00',
        'waiting_fee' => '0.00',
        'tip' => '0.00',
        'is_no_show' => false,
    ];

    protected function casts(): array
    {
        return [
            'status' => TripStatus::class,
            'scheduled_at' => 'datetime',
            'pickup_latitude' => 'decimal:7',
            'pickup_longitude' => 'decimal:7',
            'dropoff_latitude' => 'decimal:7',
            'dropoff_longitude' => 'decimal:7',
            'instructions' => 'encrypted',
            'with_companion' => 'boolean',
            'with_caregiver' => 'boolean',
            'estimated_km' => 'decimal:2',
            'estimated_minutes' => 'integer',
            'estimated_fare' => 'decimal:2',
            'actual_km' => 'decimal:2',
            'actual_minutes' => 'integer',
            'eta_at' => 'datetime',
            'payment_type' => PaymentType::class,
            'base_fare' => 'decimal:2',
            'distance_fare' => 'decimal:2',
            'time_fare' => 'decimal:2',
            'booking_fee' => 'decimal:2',
            'accessibility_fee' => 'decimal:2',
            'waiting_fee' => 'decimal:2',
            'total_fare' => 'decimal:2',
            'tip' => 'decimal:2',
            'service_fee_rate' => 'decimal:2',
            'service_fee' => 'decimal:2',
            'driver_earnings' => 'decimal:2',
            'accepted_at' => 'datetime',
            'arrived_at' => 'datetime',
            'started_at' => 'datetime',
            'completed_at' => 'datetime',
            'cancelled_at' => 'datetime',
            'is_no_show' => 'boolean',
            'driver_reminder_at' => 'datetime',
        ];
    }

    public function passenger(): BelongsTo
    {
        return $this->belongsTo(User::class, 'passenger_id')->withTrashed();
    }

    public function bookedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'booked_by_id')->withTrashed();
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(Driver::class)->withTrashed();
    }

    public function vehicle(): BelongsTo
    {
        return $this->belongsTo(Vehicle::class)->withTrashed();
    }

    public function vehicleType(): BelongsTo
    {
        return $this->belongsTo(VehicleType::class);
    }

    public function paymentMethod(): BelongsTo
    {
        return $this->belongsTo(PaymentMethod::class);
    }

    public function cancellationReason(): BelongsTo
    {
        return $this->belongsTo(CancellationReason::class);
    }

    public function accessibilityOptions(): BelongsToMany
    {
        return $this->belongsToMany(AccessibilityOption::class, 'accessibility_option_trip');
    }

    public function offers(): HasMany
    {
        return $this->hasMany(TripOffer::class);
    }

    public function events(): HasMany
    {
        return $this->hasMany(TripEvent::class);
    }

    public function checks(): HasMany
    {
        return $this->hasMany(TripCheck::class);
    }

    public function locations(): HasMany
    {
        return $this->hasMany(TripLocation::class);
    }

    public function shares(): HasMany
    {
        return $this->hasMany(TripShare::class);
    }

    public function ratings(): HasMany
    {
        return $this->hasMany(Rating::class);
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class);
    }

    public function walletTransactions(): HasMany
    {
        return $this->hasMany(WalletTransaction::class);
    }

    public function sosAlerts(): HasMany
    {
        return $this->hasMany(SosAlert::class);
    }

    public function supportTickets(): HasMany
    {
        return $this->hasMany(SupportTicket::class);
    }

    public function conversation(): HasOne
    {
        return $this->hasOne(Conversation::class);
    }

    protected function makeNumber(): string
    {
        return sprintf('MAK-%s-%06d', $this->created_at->format('Y'), $this->id);
    }

    /** Moves the trip to a new status and writes it in the log. */
    public function moveTo(TripStatus $status, ?User $by = null, array $details = []): void
    {
        DB::transaction(function () use ($status, $by, $details) {
            $current = static::lockForUpdate()->findOrFail($this->id)->status;
            if (! $current->canMoveTo($status)) {
                throw new ApiError('wrong_step', 'This step is not possible now.', 409);
            }

            $this->status = $status;
            $column = match ($status) {
                TripStatus::Accepted => 'accepted_at',
                TripStatus::Arrived => 'arrived_at',
                TripStatus::InProgress => 'started_at',
                TripStatus::Completed => 'completed_at',
                TripStatus::Cancelled => 'cancelled_at',
                default => null,
            };
            if ($column) {
                $this->{$column} = now();
            }
            $this->save();
            $this->events()->create(['status' => $status, 'user_id' => $by?->id, 'details' => $details ?: null]);
        });
    }

    /** The passenger, whoever booked it, the driver, and a caregiver who may follow trips. */
    public function isVisibleTo(User $user): bool
    {
        return $this->hasPassengerSide($user)
            || $this->driver?->user_id === $user->id
            || $user->passengerLinks()->where(['passenger_id' => $this->passenger_id, 'status' => 'active', 'can_track' => true])->exists();
    }

    public function hasPassengerSide(User $user): bool
    {
        return in_array($user->id, [$this->passenger_id, $this->booked_by_id], true);
    }

    public function scopeActive(Builder $query): void
    {
        $query->whereIn('status', TripStatus::active());
    }
}
