<?php

namespace App\Services;

use App\Models\VehicleType;

class FareCalculator
{
    /** @return array{base_fare: float, distance_fare: float, time_fare: float, booking_fee: float, total: float} */
    public function quote(VehicleType $type, float $km, int $minutes): array
    {
        $base = (float) $type->base_fare;
        $distance = round($km * (float) $type->per_km_fare, 2);
        $time = round($minutes * (float) $type->per_minute_fare, 2);
        $booking = (float) $type->booking_fee;

        // The price is a whole number of pounds. The rounding goes to the distance part.
        $total = max((float) $type->minimum_fare, round($base + $distance + $time + $booking));

        return [
            'base_fare' => $base,
            'distance_fare' => round($total - $base - $time - $booking, 2),
            'time_fare' => $time,
            'booking_fee' => $booking,
            'total' => $total,
        ];
    }
}
