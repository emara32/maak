<?php

namespace App\Models;

use App\Enums\AccessibilityCategory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class AccessibilityOption extends Model
{
    protected $fillable = [
        'key',
        'category',
        'name_en',
        'name_ar',
        'vehicle_feature_id',
        'driver_tip_en',
        'driver_tip_ar',
        'sort_order',
        'is_active',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'sort_order' => 0,
        'is_active' => true,
    ];

    protected function casts(): array
    {
        return [
            'category' => AccessibilityCategory::class,
            'sort_order' => 'integer',
            'is_active' => 'boolean',
        ];
    }

    public function vehicleFeature(): BelongsTo
    {
        return $this->belongsTo(VehicleFeature::class);
    }

    public function passengerProfiles(): BelongsToMany
    {
        return $this->belongsToMany(PassengerProfile::class, 'accessibility_option_passenger_profile');
    }

    public function trips(): BelongsToMany
    {
        return $this->belongsToMany(Trip::class, 'accessibility_option_trip');
    }
}
