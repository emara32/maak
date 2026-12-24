<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DriverSetting extends Model
{
    protected $fillable = [
        'driver_id',
        'max_pickup_km',
        'short_trips',
        'long_trips',
        'booked_trips',
        'airport_trips',
        'auto_accept',
        'next_trip_early',
        'head_home',
        'accepts_cash',
        'accepts_card',
        'accepts_wallet',
        'payout_frequency',
        'weekly_report_email',
        'show_fee_on_trips',
        'daily_goal',
        'remind_to_rest',
        'offline_when_hours_end',
        'remind_service',
        'remind_documents',
        'map_app',
        'route_type',
        'avoid_tolls',
        'avoid_highways',
        'reroute_in_traffic',
        'voice_directions',
        'read_requests_aloud',
        'speed_alert',
        'keep_screen_on',
        'dark_map_at_night',
        'clock_24h',
        'sound',
        'vibration',
        'ring_until_answer',
        'request_volume',
        'show_photo',
        'show_reviews',
        'show_phone',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'max_pickup_km' => 5,
        'short_trips' => true,
        'long_trips' => true,
        'booked_trips' => true,
        'airport_trips' => true,
        'auto_accept' => false,
        'next_trip_early' => true,
        'head_home' => false,
        'accepts_cash' => true,
        'accepts_card' => true,
        'accepts_wallet' => true,
        'payout_frequency' => 'weekly',
        'weekly_report_email' => true,
        'show_fee_on_trips' => true,
        'remind_to_rest' => true,
        'offline_when_hours_end' => false,
        'remind_service' => true,
        'remind_documents' => true,
        'map_app' => 'maak',
        'route_type' => 'fastest',
        'avoid_tolls' => false,
        'avoid_highways' => false,
        'reroute_in_traffic' => true,
        'voice_directions' => true,
        'read_requests_aloud' => false,
        'speed_alert' => true,
        'keep_screen_on' => true,
        'dark_map_at_night' => true,
        'clock_24h' => false,
        'sound' => true,
        'vibration' => true,
        'ring_until_answer' => true,
        'request_volume' => 'loud',
        'show_photo' => true,
        'show_reviews' => true,
        'show_phone' => false,
    ];

    protected function casts(): array
    {
        return [
            'max_pickup_km' => 'integer',
            'short_trips' => 'boolean',
            'long_trips' => 'boolean',
            'booked_trips' => 'boolean',
            'airport_trips' => 'boolean',
            'auto_accept' => 'boolean',
            'next_trip_early' => 'boolean',
            'head_home' => 'boolean',
            'accepts_cash' => 'boolean',
            'accepts_card' => 'boolean',
            'accepts_wallet' => 'boolean',
            'weekly_report_email' => 'boolean',
            'show_fee_on_trips' => 'boolean',
            'daily_goal' => 'decimal:2',
            'remind_to_rest' => 'boolean',
            'offline_when_hours_end' => 'boolean',
            'remind_service' => 'boolean',
            'remind_documents' => 'boolean',
            'avoid_tolls' => 'boolean',
            'avoid_highways' => 'boolean',
            'reroute_in_traffic' => 'boolean',
            'voice_directions' => 'boolean',
            'read_requests_aloud' => 'boolean',
            'speed_alert' => 'boolean',
            'keep_screen_on' => 'boolean',
            'dark_map_at_night' => 'boolean',
            'clock_24h' => 'boolean',
            'sound' => 'boolean',
            'vibration' => 'boolean',
            'ring_until_answer' => 'boolean',
            'show_photo' => 'boolean',
            'show_reviews' => 'boolean',
            'show_phone' => 'boolean',
        ];
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(Driver::class);
    }
}
