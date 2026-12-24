<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

/** @mixin \App\Models\User */
class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'username' => $this->username,
            'email' => $this->email,
            'email_verified' => $this->email_verified_at !== null,
            'phone' => $this->phone,
            'phone_verified' => $this->phone_verified_at !== null,
            'avatar_url' => $this->avatar_path ? Storage::disk('public')->url($this->avatar_path) : null,
            'date_of_birth' => $this->date_of_birth?->toDateString(),
            'status' => $this->status,
            'paused_until' => $this->paused_until,
            'has_password' => $this->password !== null,
            'google_linked' => $this->socialAccounts()->where('provider', 'google')->exists(),
            'two_factor' => $this->two_factor_method,
            'is_passenger' => $this->passengerProfile !== null,
            'driver_status' => $this->driver?->status,
            'staff_role' => $this->staff_role,
        ];
    }
}
