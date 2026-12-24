<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class TripShare extends Model
{
    protected $fillable = [
        'trip_id',
        'user_id',
        'token',
        'expires_at',
        'stopped_at',
    ];

    protected function casts(): array
    {
        return [
            'expires_at' => 'datetime',
            'stopped_at' => 'datetime',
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

    public function contacts(): BelongsToMany
    {
        return $this->belongsToMany(TrustedContact::class, 'trip_share_trusted_contact');
    }
}
