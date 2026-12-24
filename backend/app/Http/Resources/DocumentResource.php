<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Document */
class DocumentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'type' => $this->type,
            'vehicle_id' => $this->vehicle_id,
            'status' => $this->status === \App\Enums\ReviewStatus::Approved && $this->expires_on?->isPast() ? 'expired' : $this->status,
            'rejection_reason' => $this->rejection_reason,
            'issued_on' => $this->issued_on?->toDateString(),
            'expires_on' => $this->expires_on?->toDateString(),
            'front_url' => route('files.document', [$this->id, 'front']),
            'back_url' => $this->back_path ? route('files.document', [$this->id, 'back']) : null,
            'uploaded_at' => $this->created_at,
        ];
    }
}
