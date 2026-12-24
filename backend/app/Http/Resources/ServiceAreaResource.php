<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\ServiceArea */
class ServiceAreaResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $ar = app()->getLocale() === 'ar';

        return [
            'id' => $this->id,
            'name' => $ar ? $this->name_ar : $this->name_en,
            'city' => $ar ? $this->city_ar : $this->city_en,
            'latitude' => (float) $this->latitude,
            'longitude' => (float) $this->longitude,
            'radius_km' => (float) $this->radius_km,
            'demand' => $this->demand,
            'demand_updated_at' => $this->demand_updated_at,
        ];
    }
}
