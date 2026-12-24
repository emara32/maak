<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\SosAlert */
class SosResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'number' => $this->number,
            'status' => $this->status,
            'trip_id' => $this->trip_id,
            'latitude' => $this->latitude === null ? null : (float) $this->latitude,
            'longitude' => $this->longitude === null ? null : (float) $this->longitude,
            'address' => $this->address,
            'contacts' => $this->contacts->map(fn ($c) => ['name' => $c->name, 'phone' => $c->phone, 'notified_at' => $c->notified_at]),
            'emergency_numbers' => \App\Models\AppSetting::valueOf('emergency_numbers'),
            'user' => $this->when($request->user()->isStaff(), fn () => ['id' => $this->user->id, 'name' => $this->user->name, 'phone' => $this->user->phone]),
            'staff_note' => $this->when($request->user()->isStaff(), $this->staff_note),
            'answered_at' => $this->answered_at,
            'safe_at' => $this->safe_at,
            'resolved_at' => $this->resolved_at,
            'created_at' => $this->created_at,
        ];
    }
}
