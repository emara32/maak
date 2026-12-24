<?php

namespace App\Models;

use App\Enums\OfferStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TripOffer extends Model
{
    protected $fillable = [
        'trip_id',
        'driver_id',
        'status',
        'match_percent',
        'pickup_km',
        'pickup_minutes',
        'cancellation_reason_id',
        'decline_note',
        'expires_at',
        'answered_at',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'status' => 'pending',
    ];

    protected function casts(): array
    {
        return [
            'status' => OfferStatus::class,
            'match_percent' => 'integer',
            'pickup_km' => 'decimal:2',
            'pickup_minutes' => 'integer',
            'expires_at' => 'datetime',
            'answered_at' => 'datetime',
        ];
    }

    public function trip(): BelongsTo
    {
        return $this->belongsTo(Trip::class);
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(Driver::class);
    }

    public function cancellationReason(): BelongsTo
    {
        return $this->belongsTo(CancellationReason::class);
    }
}
