<?php

namespace App\Http\Controllers\Api\Driver;

use App\Enums\NotificationTopic;
use App\Enums\OfferStatus;
use App\Enums\PaymentStatus;
use App\Enums\PaymentType;
use App\Enums\TripCheckStep;
use App\Enums\TripStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Api\TripController as PassengerTrips;
use App\Http\Controllers\Controller;
use App\Http\Resources\OfferResource;
use App\Http\Resources\TripResource;
use App\Models\CancellationReason;
use App\Models\Driver;
use App\Models\Trip;
use App\Services\Notifier;
use App\Services\ShiftService;
use App\Services\TripService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/** Going online, requests, booked trips and the steps of a trip. */
class TripController extends Controller
{
    public function __construct(private TripService $trips, private ShiftService $shifts) {}

    public function online(Request $request): JsonResponse
    {
        $input = $request->validate(['online' => ['required', 'boolean'], 'latitude' => ['required_if:online,true', 'numeric', 'between:-90,90'], 'longitude' => ['required_if:online,true', 'numeric', 'between:-180,180']]);
        $driver = $this->driver();
        if ($request->boolean('online')) {
            $this->shifts->goOnline($driver, (float) $input['latitude'], (float) $input['longitude']);
        } else {
            $this->shifts->goOffline($driver);
        }

        return $this->data(['is_online' => $driver->fresh()->is_online]);
    }

    /** Send this every few seconds while online. The answer carries what the driver has to do next. */
    public function location(Request $request): JsonResponse
    {
        $input = $request->validate(['latitude' => ['required', 'numeric', 'between:-90,90'], 'longitude' => ['required', 'numeric', 'between:-180,180'], 'speed_kmh' => ['nullable', 'integer', 'between:0,300'], 'eta_minutes' => ['nullable', 'integer', 'between:0,600']]);
        $driver = $this->driver();
        $driver->update(['latitude' => $input['latitude'], 'longitude' => $input['longitude'], 'located_at' => now()]);
        $trip = $driver->trips()->active()->first();
        if ($trip) {
            if (isset($input['eta_minutes'])) {
                $trip->update(['eta_at' => now()->addMinutes((int) $input['eta_minutes'])]);
            }
            $last = $trip->locations()->latest('id')->value('recorded_at');
            if (! $last || $last->lte(now()->subSeconds(5))) {
                $trip->locations()->create(['latitude' => $input['latitude'], 'longitude' => $input['longitude'], 'speed_kmh' => $input['speed_kmh'] ?? null, 'recorded_at' => now()]);
            }
        }

        return $this->data(['is_online' => $driver->is_online, 'trip_id' => $trip?->id, 'offer' => $this->currentOffer($driver)]);
    }

    public function offer(): JsonResponse
    {
        return $this->data($this->currentOffer($this->driver()));
    }

    public function accept(int $offer): JsonResponse
    {
        $driver = $this->driver();
        $trip = $this->trips->accept($driver->offers()->findOrFail($offer), $driver);

        return $this->data(TripResource::make($trip->fresh()));
    }

    public function decline(Request $request, int $offer): JsonResponse
    {
        $input = $request->validate(['reason' => ['nullable', Rule::exists('cancellation_reasons', 'key')->where('audience', 'driver_decline')], 'note' => ['nullable', 'string', 'max:255']]);
        $driver = $this->driver();
        $reason = isset($input['reason']) ? CancellationReason::firstWhere(['audience' => 'driver_decline', 'key' => $input['reason']]) : null;
        $this->trips->decline($driver->offers()->findOrFail($offer), $driver, $reason, $input['note'] ?? null);

        return $this->done('Request declined.');
    }

    public function index(Request $request)
    {
        $filter = $request->validate(['filter' => ['nullable', 'in:completed,cancelled,booked']])['filter'] ?? null;

        return TripResource::collection($this->driver()->trips()
            ->when($filter === 'completed', fn ($q) => $q->where('status', TripStatus::Completed))
            ->when($filter === 'cancelled', fn ($q) => $q->where('status', TripStatus::Cancelled))
            ->when($filter === 'booked', fn ($q) => $q->where('status', TripStatus::Scheduled)->reorder('scheduled_at'))
            ->with(PassengerTrips::RELATIONS)->when($filter !== 'booked', fn ($q) => $q->latest('id'))->paginate($this->perPage()));
    }

    public function current(): JsonResponse
    {
        $trip = $this->driver()->trips()->active()->first();

        return $this->data($trip ? TripResource::make($trip) : null);
    }

    public function arrive(Trip $trip): JsonResponse
    {
        return $this->step($trip, fn () => $this->trips->arrive($trip, $this->me()));
    }

    public function board(Trip $trip): JsonResponse
    {
        return $this->step($trip, fn () => $this->trips->move($trip, TripStatus::Boarding, $this->me()));
    }

    /** The safety steps at boarding and drop-off. */
    public function check(Request $request, Trip $trip): JsonResponse
    {
        $input = $request->validate(['step' => ['required', Rule::enum(TripCheckStep::class)], 'checked' => ['sometimes', 'boolean']]);

        return $this->step($trip, function () use ($trip, $input) {
            if (! in_array($trip->status, [TripStatus::Arrived, TripStatus::Boarding, TripStatus::InProgress], true)) {
                throw new ApiError('wrong_step', 'This step is not possible now.', 409);
            }
            ($input['checked'] ?? true)
                ? $trip->checks()->firstOrCreate(['step' => $input['step']], ['checked_at' => now()])
                : $trip->checks()->where('step', $input['step'])->delete();
        });
    }

    public function start(Trip $trip): JsonResponse
    {
        return $this->step($trip, fn () => $this->trips->begin($trip, $this->me()));
    }

    public function complete(Trip $trip): JsonResponse
    {
        return $this->step($trip, fn () => $this->trips->complete($trip, $this->me()));
    }

    public function cashReceived(Trip $trip): JsonResponse
    {
        return $this->step($trip, function () use ($trip) {
            $payment = $trip->payments()->where(['type' => PaymentType::Cash, 'status' => PaymentStatus::Pending])->first()
                ?? throw new ApiError('nothing_to_pay', 'This trip is already paid.', 409);
            $payment->forceFill(['status' => PaymentStatus::Paid, 'paid_at' => now()])->save();
        });
    }

    public function cancel(Request $request, Trip $trip): JsonResponse
    {
        $input = $request->validate(['reason' => ['required', Rule::exists('cancellation_reasons', 'key')->where('audience', 'driver_cancel')], 'note' => ['nullable', 'string', 'max:500']]);
        $this->mine($trip);
        if ($input['reason'] === 'no_show') {
            $this->trips->noShow($trip, $this->driver());
        } else {
            $this->trips->cancelByDriver($trip, $this->driver(), CancellationReason::firstWhere(['audience' => 'driver_cancel', 'key' => $input['reason']]), $input['note'] ?? null);
        }

        return $this->done('The trip was cancelled.');
    }

    /** Trips booked for later that this driver could take. */
    public function openBooked(): JsonResponse
    {
        $driver = $this->driver();
        $trips = Trip::where('status', TripStatus::Scheduled)->whereNull('driver_id')->where('scheduled_at', '>', now())
            ->where('passenger_id', '!=', $driver->user_id)->with(PassengerTrips::RELATIONS)->orderBy('scheduled_at')->limit(100)->get()
            ->filter(fn (Trip $trip) => $this->suits($driver, $trip))->take(30)->values();

        return $this->data($trips->map(fn (Trip $trip) => [
            'id' => $trip->id, 'number' => $trip->number, 'scheduled_at' => $trip->scheduled_at,
            'pickup' => ['name' => $trip->pickup_name, 'latitude' => (float) $trip->pickup_latitude, 'longitude' => (float) $trip->pickup_longitude],
            'dropoff' => ['name' => $trip->dropoff_name], 'km' => (float) $trip->estimated_km, 'minutes' => $trip->estimated_minutes, 'fare' => (float) $trip->estimated_fare,
            'payment_type' => $trip->payment_type, 'needs' => $trip->accessibilityOptions->pluck('key'),
        ]));
    }

    public function claimBooked(Trip $trip, Notifier $notifier): JsonResponse
    {
        $driver = $this->driver();
        abort_unless($trip->status === TripStatus::Scheduled && $trip->passenger_id !== $driver->user_id && $this->suits($driver, $trip), 404);

        // Two hours apart, so the driver can keep every promise.
        $clash = $driver->trips()->where('status', TripStatus::Scheduled)->whereBetween('scheduled_at', [$trip->scheduled_at->copy()->subHours(2), $trip->scheduled_at->copy()->addHours(2)])->exists();
        if ($clash) {
            throw new ApiError('time_clash', 'You have another booked trip near this time.', 409);
        }
        $taken = Trip::whereKey($trip->id)->where('status', TripStatus::Scheduled)->whereNull('driver_id')
            ->update(['driver_id' => $driver->id, 'vehicle_id' => $driver->activeVehicle->id]);
        if (! $taken) {
            throw new ApiError('offer_gone', 'This request is no longer available.', 409);
        }
        $notifier->send($trip->passenger, NotificationTopic::BookedTrips, 'rides', 'A driver took your booked ride', ':name will drive you.', ['name' => $driver->user->name], ['trip_id' => $trip->id]);

        return $this->data(TripResource::make($trip->fresh()));
    }

    public function releaseBooked(Trip $trip): JsonResponse
    {
        $this->mine($trip);
        if (! Trip::whereKey($trip->id)->where('status', TripStatus::Scheduled)->update(['driver_id' => null, 'vehicle_id' => null, 'driver_reminder_at' => null])) {
            throw new ApiError('wrong_step', 'This step is not possible now.', 409);
        }

        return $this->done('You gave this trip back.');
    }

    public function remindBooked(Request $request, Trip $trip): JsonResponse
    {
        $this->mine($trip);
        abort_unless($trip->status === TripStatus::Scheduled, 404);
        $minutes = $request->validate(['minutes_before' => ['required', 'integer', 'between:5,1440']])['minutes_before'];
        $trip->update(['driver_reminder_at' => $trip->scheduled_at->copy()->subMinutes((int) $minutes)]);

        return $this->data(['driver_reminder_at' => $trip->driver_reminder_at]);
    }

    private function step(Trip $trip, callable $action): JsonResponse
    {
        $this->mine($trip);
        $action();

        return $this->data(TripResource::make($trip->fresh()));
    }

    private function mine(Trip $trip): void
    {
        abort_unless($trip->driver_id === $this->driver()->id, 404);
    }

    private function suits(Driver $driver, Trip $trip): bool
    {
        $type = $driver->activeVehicle?->type;

        return $type && ($trip->vehicleType->is_accessible ? $type->is_accessible : $type->id === $trip->vehicle_type_id)
            && Driver::whereKey($driver->id)->where('status', 'approved')->suitableFor($trip)->exists();
    }

    private function currentOffer(Driver $driver): ?OfferResource
    {
        $offer = $driver->offers()->where('status', OfferStatus::Pending)->where('expires_at', '>', now())
            ->with(['trip.passenger.passengerProfile', 'trip.accessibilityOptions'])->latest('id')->first();

        return $offer ? OfferResource::make($offer) : null;
    }
}
