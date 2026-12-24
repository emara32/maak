<?php

namespace App\Services;

/**
 * Estimates the road distance and time from two points, without a map company.
 * To use real roads and traffic, bind a class that calls a routing API in AppServiceProvider.
 */
class RouteEstimator
{
    private const ROAD_FACTOR = 1.3;

    private const CITY_KMH = 28;

    /** @return array{km: float, minutes: int} */
    public function between(float $lat1, float $lng1, float $lat2, float $lng2): array
    {
        $km = max(0.1, round(self::straightKm($lat1, $lng1, $lat2, $lng2) * self::ROAD_FACTOR, 2));

        return ['km' => $km, 'minutes' => max(2, (int) ceil($km / self::CITY_KMH * 60))];
    }

    public static function straightKm(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $a = sin(deg2rad($lat2 - $lat1) / 2) ** 2
            + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin(deg2rad($lng2 - $lng1) / 2) ** 2;

        return 6371 * 2 * asin(min(1, sqrt($a)));
    }
}
