<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Services\ShiftService;

/** @mixin \App\Models\Driver */
class DriverResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'number' => $this->number,
            'status' => $this->status,
            'status_reason' => $this->status_reason,
            'missing_documents' => ShiftService::missingDocuments($this->resource),
            'has_national_id' => $this->national_id_hash !== null,
            'bio' => $this->bio,
            'languages' => $this->languages->pluck('language'),
            'areas' => ServiceAreaResource::collection($this->serviceAreas),
            'is_online' => $this->is_online,
            'rating' => $this->rating_average,
            'rating_count' => $this->rating_count,
            'trips_count' => $this->trips_count,
            'acceptance_rate' => $this->acceptance_rate,
            'training_completed_at' => $this->training_completed_at,
            'training_expires_on' => $this->training_expires_on?->toDateString(),
            'joined_at' => $this->created_at,
            'active_vehicle' => VehicleResource::make($this->activeVehicle),
        ];
    }
}
