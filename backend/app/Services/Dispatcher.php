<?php

namespace App\Services;

use App\Enums\NotificationTopic;
use App\Enums\OfferStatus;
use App\Enums\TripStatus;
use App\Jobs\CheckTripOffers;
use App\Models\AppSetting;
use App\Models\Driver;
use App\Models\Trip;
use App\Models\TripOffer;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/** Offers a trip to one suitable driver at a time, the nearest first. */
class Dispatcher
{
    private const LOCATION_MINUTES = 10;

    public function __construct(private RouteEstimator $routes, private Notifier $notifier) {}

    /**
     * Moves the search forward: closes an offer that ran out of time and asks the next driver.
     * Safe to call at any time and from several places at once.
     */
    public function advance(Trip $trip): void
    {
        [$offer, $gaveUp] = DB::transaction(function () use ($trip) {
            $locked = Trip::lockForUpdate()->find($trip->id);
            if (! $locked || $locked->status !== TripStatus::Searching) {
                return [null, false];
            }

            $locked->offers()->where('status', OfferStatus::Pending)->where('expires_at', '<=', now())
                ->update(['status' => OfferStatus::Expired]);
            if ($locked->offers()->where('status', OfferStatus::Pending)->exists()) {
                return [null, false];
            }

            if ($candidate = $this->candidates($locked)->first()) {
                return [$this->offer($locked, $candidate), false];
            }

            $since = $locked->events()->where('status', TripStatus::Searching)->max('created_at') ?? $locked->created_at;
            // A booked trip is searched for until its time has come.
            $since = max($since, (string) $locked->scheduled_at);
            if ($since <= now()->toDateTimeString() && now()->diffInMinutes($since, true) >= AppSetting::valueOf('search_minutes', 5)) {
                $locked->moveTo(TripStatus::NoDriver);

                return [null, true];
            }

            return [null, false];
        });

        $trip->refresh();
        if ($offer) {
            $this->notifier->send($offer->driver->user, NotificationTopic::RideRequests, 'rides', 'New ride request',
                ':place, :km km away', ['place' => $trip->pickup_name, 'km' => $offer->pickup_km], ['trip_id' => $trip->id, 'offer_id' => $offer->id]);
        }
        if ($gaveUp) {
            $this->notifier->send($trip->passenger, NotificationTopic::RideRequests, 'rides', 'No driver was found',
                'No suitable driver is free now. You can try again.', [], ['trip_id' => $trip->id]);
        }
    }

    /** Starts the search, and checks again when the offer runs out, if a queue worker is running. */
    public function start(Trip $trip): void
    {
        $this->advance($trip);
        if ($trip->status === TripStatus::Searching && config('queue.default') !== 'sync') {
            CheckTripOffers::dispatch($trip->id)->delay(now()->addSeconds($this->offerSeconds() + 1));
        }
    }

    /** @return Collection<int, array{driver: Driver, km: float, minutes: int}> */
    private function candidates(Trip $trip): Collection
    {
        $trip->loadMissing('vehicleType');
        $lat = (float) $trip->pickup_latitude;
        $lng = (float) $trip->pickup_longitude;
        $reach = 0.4; // About 40 km. The driver's own limit is checked below.
        $payment = 'accepts_'.$trip->payment_type->value;

        return Driver::available()->suitableFor($trip)
            ->where('user_id', '!=', $trip->passenger_id)
            ->whereBetween('latitude', [$lat - $reach, $lat + $reach])
            ->whereBetween('longitude', [$lng - $reach, $lng + $reach])
            ->where('located_at', '>=', now()->subMinutes(self::LOCATION_MINUTES))
            ->whereNotIn('id', $trip->offers()->select('driver_id'))
            ->whereDoesntHave('offers', fn ($offer) => $offer->where('status', OfferStatus::Pending)->where('expires_at', '>', now()))
            ->whereHas('settings', fn ($settings) => $settings->where($payment, true)
                ->when($trip->estimated_km < 3, fn ($q) => $q->where('short_trips', true))
                ->when($trip->estimated_km > 20, fn ($q) => $q->where('long_trips', true))
                ->when($trip->scheduled_at, fn ($q) => $q->where('booked_trips', true)))
            ->whereHas('activeVehicle.type', fn ($type) => $trip->vehicleType->is_accessible
                ? $type->where('is_accessible', true)
                : $type->where('id', $trip->vehicle_type_id))
            ->with(['settings', 'activeVehicle', 'languages', 'user'])
            ->get()
            ->map(fn (Driver $driver) => ['driver' => $driver] + $this->routes->between((float) $driver->latitude, (float) $driver->longitude, $lat, $lng))
            ->filter(fn (array $row) => $row['km'] <= $row['driver']->settings->max_pickup_km)
            ->sortBy('km')->values();
    }

    /** @param array{driver: Driver, km: float, minutes: int} $candidate */
    private function offer(Trip $trip, array $candidate): TripOffer
    {
        // Equipment always matches here. Sign language is the one wish a driver may not meet.
        $signs = $trip->accessibilityOptions()->where('key', 'sign_language')->exists()
            && ! $candidate['driver']->languages->contains('language', 'sign_language');

        return $trip->offers()->create([
            'driver_id' => $candidate['driver']->id,
            'match_percent' => $signs ? 90 : 100,
            'pickup_km' => $candidate['km'],
            'pickup_minutes' => $candidate['minutes'],
            'expires_at' => now()->addSeconds($this->offerSeconds()),
        ]);
    }

    private function offerSeconds(): int
    {
        return (int) AppSetting::valueOf('offer_seconds', 12);
    }
}
