<?php

namespace App\Models;

use App\Models\Concerns\HasNumber;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SosAlert extends Model
{
    use HasNumber;

    protected $fillable = [
        'user_id',
        'trip_id',
        'latitude',
        'longitude',
        'address',
        'safe_at',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'status' => 'open',
    ];

    protected function casts(): array
    {
        return [
            'latitude' => 'decimal:7',
            'longitude' => 'decimal:7',
            'answered_at' => 'datetime',
            'safe_at' => 'datetime',
            'resolved_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    public function trip(): BelongsTo
    {
        return $this->belongsTo(Trip::class);
    }

    public function handler(): BelongsTo
    {
        return $this->belongsTo(User::class, 'handled_by');
    }

    public function contacts(): HasMany
    {
        return $this->hasMany(SosAlertContact::class);
    }

    protected function makeNumber(): string
    {
        return sprintf('SOS-%s-%04d', $this->created_at->format('Y'), $this->id);
    }
}
