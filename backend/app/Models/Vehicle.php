<?php

namespace App\Models;

use App\Enums\ReviewStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Vehicle extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'driver_id',
        'vehicle_type_id',
        'make_model',
        'model_year',
        'color',
        'plate_number',
        'passenger_seats',
        'is_active',
        'odometer_km',
        'wheelchair_places',
        'accepts_manual_wheelchair',
        'accepts_folding_wheelchair',
        'accepts_electric_wheelchair',
        'wheelchair_entry',
        'ramp_width_cm',
        'ramp_max_weight_kg',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'passenger_seats' => 4,
        'status' => 'pending',
        'is_active' => false,
        'wheelchair_places' => 0,
        'accepts_manual_wheelchair' => false,
        'accepts_folding_wheelchair' => false,
        'accepts_electric_wheelchair' => false,
    ];

    protected function casts(): array
    {
        return [
            'model_year' => 'integer',
            'passenger_seats' => 'integer',
            'status' => ReviewStatus::class,
            'is_active' => 'boolean',
            'odometer_km' => 'integer',
            'wheelchair_places' => 'integer',
            'accepts_manual_wheelchair' => 'boolean',
            'accepts_folding_wheelchair' => 'boolean',
            'accepts_electric_wheelchair' => 'boolean',
            'ramp_width_cm' => 'integer',
            'ramp_max_weight_kg' => 'integer',
        ];
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(Driver::class);
    }

    public function type(): BelongsTo
    {
        return $this->belongsTo(VehicleType::class, 'vehicle_type_id');
    }

    public function features(): BelongsToMany
    {
        return $this->belongsToMany(VehicleFeature::class, 'vehicle_vehicle_feature')->withPivot('is_enabled', 'status', 'approved_until')->withTimestamps();
    }

    public function photos(): HasMany
    {
        return $this->hasMany(VehiclePhoto::class);
    }

    public function documents(): HasMany
    {
        return $this->hasMany(Document::class);
    }

    public function services(): HasMany
    {
        return $this->hasMany(VehicleService::class);
    }

    public function trips(): HasMany
    {
        return $this->hasMany(Trip::class);
    }
}
