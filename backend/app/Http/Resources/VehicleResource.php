<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Vehicle */
class VehicleResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'type' => $this->type->key,
            'make_model' => $this->make_model,
            'model_year' => $this->model_year,
            'color' => $this->color,
            'plate_number' => $this->plate_number,
            'passenger_seats' => $this->passenger_seats,
            'status' => $this->status,
            'is_active' => $this->is_active,
            'odometer_km' => $this->odometer_km,
            'wheelchair' => [
                'places' => $this->wheelchair_places,
                'accepts_manual' => $this->accepts_manual_wheelchair,
                'accepts_folding' => $this->accepts_folding_wheelchair,
                'accepts_electric' => $this->accepts_electric_wheelchair,
                'entry' => $this->wheelchair_entry,
                'ramp_width_cm' => $this->ramp_width_cm,
                'ramp_max_weight_kg' => $this->ramp_max_weight_kg,
            ],
            'features' => $this->features->map(fn ($feature) => [
                'key' => $feature->key,
                'name' => app()->getLocale() === 'ar' ? $feature->name_ar : $feature->name_en,
                'is_enabled' => (bool) $feature->pivot->is_enabled,
                'status' => $feature->pivot->status,
                'approved_until' => $feature->pivot->approved_until,
            ]),
            'photos' => $this->photos->map(fn ($photo) => [
                'id' => $photo->id,
                'position' => $photo->position,
                'status' => $photo->status,
                'url' => route('files.vehicle-photo', $photo->id),
            ]),
        ];
    }
}
