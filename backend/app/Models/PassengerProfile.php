<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class PassengerProfile extends Model
{
    protected $fillable = [
        'user_id',
        'accessibility_notes',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'rating_count' => 0,
        'trips_count' => 0,
    ];

    protected function casts(): array
    {
        return [
            'accessibility_notes' => 'encrypted',
            'rating_average' => 'decimal:2',
            'rating_count' => 'integer',
            'trips_count' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function accessibilityOptions(): BelongsToMany
    {
        return $this->belongsToMany(AccessibilityOption::class, 'accessibility_option_passenger_profile');
    }
}
