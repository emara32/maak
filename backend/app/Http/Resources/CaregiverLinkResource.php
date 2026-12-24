<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\CaregiverLink */
class CaregiverLinkResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $mine = $this->passenger_id === $request->user()->id;
        $other = $mine ? $this->caregiver : $this->passenger;

        return [
            'id' => $this->id,
            'my_role' => $mine ? 'passenger' : 'caregiver',
            'person' => ['id' => $other->id, 'name' => $other->name, 'phone' => $other->phone],
            'status' => $this->status,
            'can_book' => $this->can_book,
            'can_track' => $this->can_track,
            'can_edit_preferences' => $this->can_edit_preferences,
            'can_view_trips' => $this->can_view_trips,
            'can_view_contacts' => $this->can_view_contacts,
            'accepted_at' => $this->accepted_at,
        ];
    }
}
