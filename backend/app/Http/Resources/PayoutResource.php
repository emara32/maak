<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Payout */
class PayoutResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'number' => $this->number,
            'kind' => $this->kind,
            'amount' => (float) $this->amount,
            'status' => $this->status,
            'failure_reason' => $this->failure_reason,
            'account' => PayoutAccountResource::make($this->account),
            'period_start' => $this->period_start?->toDateString(),
            'period_end' => $this->period_end?->toDateString(),
            'expected_on' => $this->expected_on?->toDateString(),
            'driver' => $this->when($request->user()->isStaff(), fn () => ['id' => $this->driver->id, 'number' => $this->driver->number, 'name' => $this->driver->user->name]),
            'requested_at' => $this->created_at,
            'processing_at' => $this->processing_at,
            'received_at' => $this->received_at,
            'failed_at' => $this->failed_at,
        ];
    }
}
