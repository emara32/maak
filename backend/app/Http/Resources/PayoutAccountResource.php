<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\PayoutAccount */
class PayoutAccountResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'type' => $this->type,
            'bank' => $this->bank ? (app()->getLocale() === 'ar' ? $this->bank->name_ar : $this->bank->name_en) : null,
            'account_name' => $this->account_name,
            'last_four' => $this->last_four,
            'status' => $this->status,
            'is_main' => $this->is_main,
        ];
    }
}
