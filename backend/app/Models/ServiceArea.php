<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class ServiceArea extends Model
{
    protected $fillable = [
        'name_en',
        'name_ar',
        'city_en',
        'city_ar',
        'latitude',
        'longitude',
        'radius_km',
        'demand',
        'demand_updated_at',
        'is_active',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'radius_km' => '3.00',
        'demand' => 'low',
        'is_active' => true,
    ];

    protected function casts(): array
    {
        return [
            'latitude' => 'decimal:7',
            'longitude' => 'decimal:7',
            'radius_km' => 'decimal:2',
            'demand_updated_at' => 'datetime',
            'is_active' => 'boolean',
        ];
    }

    public function drivers(): BelongsToMany
    {
        return $this->belongsToMany(Driver::class, 'driver_service_area');
    }
}
