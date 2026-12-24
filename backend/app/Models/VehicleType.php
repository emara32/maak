<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class VehicleType extends Model
{
    protected $fillable = [
        'key',
        'name_en',
        'name_ar',
        'description_en',
        'description_ar',
        'passenger_seats',
        'is_accessible',
        'is_bookable',
        'base_fare',
        'per_km_fare',
        'per_minute_fare',
        'booking_fee',
        'minimum_fare',
        'sort_order',
        'is_active',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'passenger_seats' => 4,
        'is_accessible' => false,
        'is_bookable' => true,
        'per_minute_fare' => '0.00',
        'booking_fee' => '0.00',
        'minimum_fare' => '0.00',
        'sort_order' => 0,
        'is_active' => true,
    ];

    protected function casts(): array
    {
        return [
            'passenger_seats' => 'integer',
            'is_accessible' => 'boolean',
            'is_bookable' => 'boolean',
            'base_fare' => 'decimal:2',
            'per_km_fare' => 'decimal:2',
            'per_minute_fare' => 'decimal:2',
            'booking_fee' => 'decimal:2',
            'minimum_fare' => 'decimal:2',
            'sort_order' => 'integer',
            'is_active' => 'boolean',
        ];
    }

    public function vehicles(): HasMany
    {
        return $this->hasMany(Vehicle::class);
    }

    public function trips(): HasMany
    {
        return $this->hasMany(Trip::class);
    }
}
