<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Message */
class MessageResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'type' => $this->type,
            'body' => $this->body,
            'is_mine' => $this->sender_id === $request->user()->id,
            'sender' => $this->sender ? ($this->sender->staff_role ? __('Support') : strtok($this->sender->name, ' ')) : null,
            'attachments' => AttachmentResource::collection($this->attachments),
            'read_at' => $this->read_at,
            'created_at' => $this->created_at,
        ];
    }
}
