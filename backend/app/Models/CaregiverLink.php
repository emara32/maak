<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CaregiverLink extends Model
{
    protected $fillable = [
        'passenger_id',
        'caregiver_id',
        'status',
        'can_book',
        'can_track',
        'can_edit_preferences',
        'can_view_trips',
        'can_view_contacts',
        'accepted_at',
        'revoked_at',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'status' => 'pending',
        'can_book' => false,
        'can_track' => true,
        'can_edit_preferences' => false,
        'can_view_trips' => false,
        'can_view_contacts' => false,
    ];

    protected function casts(): array
    {
        return [
            'can_book' => 'boolean',
            'can_track' => 'boolean',
            'can_edit_preferences' => 'boolean',
            'can_view_trips' => 'boolean',
            'can_view_contacts' => 'boolean',
            'accepted_at' => 'datetime',
            'revoked_at' => 'datetime',
        ];
    }

    public function passenger(): BelongsTo
    {
        return $this->belongsTo(User::class, 'passenger_id');
    }

    public function caregiver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'caregiver_id');
    }
}
