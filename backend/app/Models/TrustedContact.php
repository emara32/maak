<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TrustedContact extends Model
{
    protected $fillable = [
        'user_id',
        'name',
        'phone',
        'relationship',
        'is_primary',
        'notify_on_sos',
        'notify_on_trip_start',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'is_primary' => false,
        'notify_on_sos' => true,
        'notify_on_trip_start' => false,
    ];

    protected function casts(): array
    {
        return [
            'is_primary' => 'boolean',
            'notify_on_sos' => 'boolean',
            'notify_on_trip_start' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
