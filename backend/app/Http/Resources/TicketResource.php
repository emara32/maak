<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\SupportTicket */
class TicketResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $staff = $request->user()->isStaff();

        return [
            'id' => $this->id,
            'number' => $this->number,
            'kind' => $this->kind,
            'category' => $this->category?->key,
            'trip_id' => $this->trip_id,
            'description' => $this->description,
            'contact_method' => $this->contact_method,
            'occurred_at' => $this->occurred_at,
            'location' => $this->location,
            'is_urgent' => $this->is_urgent,
            'has_injury' => $this->has_injury,
            'details' => $this->details,
            'status' => $this->status,
            'attachments' => AttachmentResource::collection($this->attachments),
            'user' => $this->when($staff, fn () => ['id' => $this->user->id, 'name' => $this->user->name, 'phone' => $this->user->phone]),
            'about_user' => $this->when($staff && $this->about_user_id, fn () => ['id' => $this->aboutUser->id, 'name' => $this->aboutUser->name]),
            'assigned_to' => $this->when($staff, $this->assigned_to),
            'created_at' => $this->created_at,
        ];
    }
}
