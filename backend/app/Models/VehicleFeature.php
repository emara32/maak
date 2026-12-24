<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class VehicleFeature extends Model
{
    protected $fillable = [
        'key',
        'name_en',
        'name_ar',
        'needs_inspection',
        'sort_order',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'needs_inspection' => false,
        'sort_order' => 0,
    ];

    protected function casts(): array
    {
        return [
            'needs_inspection' => 'boolean',
            'sort_order' => 'integer',
        ];
    }

    public function vehicles(): BelongsToMany
    {
        return $this->belongsToMany(Vehicle::class, 'vehicle_vehicle_feature')->withPivot('is_enabled', 'status', 'approved_until')->withTimestamps();
    }

    public function accessibilityOptions(): HasMany
    {
        return $this->hasMany(AccessibilityOption::class);
    }
}
