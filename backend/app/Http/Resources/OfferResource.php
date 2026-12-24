<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\TripOffer */
class OfferResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $trip = $this->trip;
        $ar = app()->getLocale() === 'ar';
        $rate = (float) \App\Models\AppSetting::valueOf('service_fee_percent', 15);

        return [
            'id' => $this->id,
            'status' => $this->status,
            'expires_at' => $this->expires_at,
            'seconds_left' => max(0, (int) ceil(now()->diffInSeconds($this->expires_at, false))),
            'match_percent' => $this->match_percent,
            'pickup_km' => (float) $this->pickup_km,
            'pickup_minutes' => $this->pickup_minutes,
            'trip' => [
                'id' => $trip->id,
                'pickup' => ['name' => $trip->pickup_name, 'address' => $trip->pickup_address, 'latitude' => (float) $trip->pickup_latitude, 'longitude' => (float) $trip->pickup_longitude],
                'dropoff' => ['name' => $trip->dropoff_name, 'address' => $trip->dropoff_address],
                'km' => (float) $trip->estimated_km,
                'minutes' => $trip->estimated_minutes,
                'fare' => (float) $trip->estimated_fare,
                'your_earnings' => round((float) $trip->estimated_fare * (1 - $rate / 100), 2),
                'payment_type' => $trip->payment_type,
                'passenger' => ['first_name' => strtok($trip->passenger->name, ' '), 'rating' => $trip->passenger->passengerProfile?->rating_average],
                'needs' => $trip->accessibilityOptions->map(fn ($o) => ['key' => $o->key, 'name' => $ar ? $o->name_ar : $o->name_en, 'driver_tip' => $ar ? $o->driver_tip_ar : $o->driver_tip_en]),
                'with_companion' => $trip->with_companion,
                'with_caregiver' => $trip->with_caregiver,
            ],
        ];
    }
}
