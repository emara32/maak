<?php

namespace App\Models;

use App\Enums\TripStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TripEvent extends Model
{
    public const UPDATED_AT = null;

    protected $fillable = [
        'trip_id',
        'user_id',
        'status',
        'details',
    ];

    protected function casts(): array
    {
        return [
            'status' => TripStatus::class,
            'details' => 'array',
            'created_at' => 'datetime',
        ];
    }

    public function trip(): BelongsTo
    {
        return $this->belongsTo(Trip::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
