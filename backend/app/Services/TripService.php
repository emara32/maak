<?php

namespace App\Services;

use App\Contracts\PaymentGateway;
use App\Enums\NotificationTopic;
use App\Enums\OfferStatus;
use App\Enums\PaymentStatus;
use App\Enums\PaymentType;
use App\Enums\TripStatus;
use App\Enums\WalletTransactionType;
use App\Exceptions\ApiError;
use App\Exceptions\PaymentFailed;
use App\Models\AppSetting;
use App\Models\CancellationReason;
use App\Models\Driver;
use App\Models\Payment;
use App\Models\PaymentMethod;
use App\Models\Trip;
use App\Models\TripOffer;
use App\Models\User;
use Illuminate\Support\Facades\DB;

/** The steps of a trip after it is requested. */
class TripService
{
    public function __construct(
        private Dispatcher $dispatcher,
        private Notifier $notifier,
        private PaymentGateway $gateway,
        private RouteEstimator $routes,
    ) {}

    public function accept(TripOffer $offer, Driver $driver): Trip
    {
        $trip = DB::transaction(function () use ($offer, $driver) {
            // Locked in this order everywhere: driver, trip, offer.
            $driver = Driver::lockForUpdate()->findOrFail($driver->id);
            $trip = Trip::lockForUpdate()->findOrFail($offer->trip_id);
            $offer = TripOffer::lockForUpdate()->findOrFail($offer->id);

            if ($offer->status !== OfferStatus::Pending || $offer->expires_at->isPast() || $trip->status !== TripStatus::Searching) {
                throw new ApiError('offer_gone', 'This request is no longer available.', 409);
            }
            if ($driver->trips()->active()->exists()) {
                throw new ApiError('already_on_trip', 'Finish your current trip first.', 409);
            }

            $offer->update(['status' => OfferStatus::Accepted, 'answered_at' => now()]);
            $trip->driver_id = $driver->id;
            $trip->vehicle_id = $driver->activeVehicle->id;
            $trip->eta_at = now()->addMinutes($offer->pickup_minutes);
            $trip->moveTo(TripStatus::Accepted, $driver->user);

            return $trip;
        });
        $this->updateAcceptanceRate($driver);
        $this->tellPassenger($trip, 'Your driver is on the way', ':name accepted your ride.', ['name' => $driver->user->name]);

        return $trip;
    }

    public function decline(TripOffer $offer, Driver $driver, ?CancellationReason $reason, ?string $note): void
    {
        $changed = TripOffer::whereKey($offer->id)->where('status', OfferStatus::Pending)->update([
            'status' => OfferStatus::Declined, 'answered_at' => now(),
            'cancellation_reason_id' => $reason?->id, 'decline_note' => $note,
        ]);
        if (! $changed) {
            throw new ApiError('offer_gone', 'This request is no longer available.', 409);
        }
        if ($reason?->takes_driver_offline) {
            $this->equipmentProblem($driver, $reason);
        }
        $this->updateAcceptanceRate($driver);
        $this->dispatcher->start($offer->trip);
    }

    public function arrive(Trip $trip, User $by): void
    {
        $this->move($trip, TripStatus::Arrived, $by);
        $this->tellPassenger($trip, 'Your driver has arrived', 'Your driver is at :place.', ['place' => $trip->pickup_name]);
    }

    public function begin(Trip $trip, User $by): void
    {
        $this->move($trip, TripStatus::InProgress, $by, function (Trip $trip) {
            $missing = array_diff(['help_offered', 'seat_belt'], $trip->checks()->get()->pluck('step.value')->all());
            if ($missing !== []) {
                throw new ApiError('checks_missing', 'Finish the boarding checks first.', 409);
            }
            $trip->eta_at = now()->addMinutes($trip->estimated_minutes);
        });
        $this->tellPassenger($trip, 'Your trip has started', 'You are on the way to :place.', ['place' => $trip->dropoff_name]);
    }

    /** Ends the trip, sets the final fare and moves the money. */
    public function complete(Trip $trip, User $by): void
    {
        $payment = DB::transaction(function () use ($trip, $by) {
            $this->move($trip, TripStatus::Completed, $by, function (Trip $trip) {
                // The passenger pays the price they agreed to.
                $rate = (float) AppSetting::valueOf('service_fee_percent', 15);
                $total = (float) $trip->estimated_fare;
                $trip->total_fare = $total;
                $trip->service_fee_rate = $rate;
                $trip->service_fee = round($total * $rate / 100, 2);
                $trip->driver_earnings = round($total - $trip->service_fee, 2);
                $trip->actual_km = $this->drivenKm($trip) ?? $trip->estimated_km;
                $trip->actual_minutes = max(1, (int) round($trip->started_at->diffInMinutes(now(), true)));
            });

            $payment = Payment::create([
                'trip_id' => $trip->id, 'user_id' => $trip->passenger_id, 'type' => $trip->payment_type,
                'payment_method_id' => $trip->payment_method_id, 'amount' => $trip->total_fare,
            ]);

            // Cash stays with the driver, so only the fee goes through the wallet.
            $wallet = $trip->driver->wallet()->firstOrCreate();
            if ($trip->payment_type !== PaymentType::Cash) {
                $wallet->add(WalletTransactionType::TripFare, (string) $trip->total_fare, $trip);
            }
            $wallet->add(WalletTransactionType::ServiceFee, '-'.$trip->service_fee, $trip);

            $trip->driver->forceFill(['trips_count' => $trip->driver->trips()->where('status', TripStatus::Completed)->count()])->save();
            $trip->passenger->passengerProfile?->increment('trips_count');

            return $payment;
        });

        // The payment company is called after the trip is saved, so a slow answer never blocks it.
        if ($trip->payment_type !== PaymentType::Cash) {
            $this->charge($payment);
        }
        $this->tellPassenger($trip, 'You have arrived', 'The fare is :amount EGP. Rate your trip.', ['amount' => $trip->total_fare]);
    }

    public function charge(Payment $payment): bool
    {
        $method = $payment->paymentMethod;
        try {
            if (! $method) {
                throw new PaymentFailed('The payment method was removed.');
            }
            $reference = $this->gateway->charge($method, $payment);
            $payment->forceFill([
                'status' => PaymentStatus::Paid, 'gateway' => $this->gateway->name(),
                'gateway_reference' => $reference, 'paid_at' => now(), 'failure_reason' => null,
            ])->save();

            return true;
        } catch (PaymentFailed $e) {
            $payment->forceFill(['status' => PaymentStatus::Failed, 'gateway' => $this->gateway->name(), 'failure_reason' => $e->getMessage()])->save();
            $this->notifier->send($payment->user, NotificationTopic::Payments, 'payments', 'Payment did not go through',
                'Choose another way to pay for your trip.', [], ['trip_id' => $payment->trip_id]);

            return false;
        }
    }

    public function tip(Trip $trip, PaymentMethod $method, float $amount): void
    {
        if ($trip->status !== TripStatus::Completed || $trip->completed_at->lt(now()->subDays(7))) {
            throw new ApiError('tip_closed', 'You can tip up to 7 days after a completed trip.', 409);
        }
        $payment = DB::transaction(function () use ($trip, $method, $amount) {
            $trip = Trip::lockForUpdate()->findOrFail($trip->id);
            if ((float) $trip->tip > 0 || $trip->payments()->where('status', PaymentStatus::Pending)->where('type', '!=', PaymentType::Cash)->exists()) {
                throw new ApiError('already_tipped', 'You already tipped for this trip.', 409);
            }

            return Payment::create([
                'trip_id' => $trip->id, 'user_id' => $trip->passenger_id, 'payment_method_id' => $method->id,
                'type' => $method->type, 'amount' => $amount,
            ]);
        });
        if (! $this->charge($payment)) {
            throw new ApiError('payment_failed', 'The payment did not go through. Try another payment method.', 402);
        }
        DB::transaction(function () use ($trip, $amount) {
            $trip->driver->wallet->add(WalletTransactionType::Tip, (string) $amount, $trip);
            $trip->forceFill(['tip' => $amount, 'driver_earnings' => round((float) $trip->driver_earnings + $amount, 2)])->save();
        });
        $this->notifier->send($trip->driver->user, NotificationTopic::Earnings, 'payments', 'You got a tip', ':amount EGP from your last trip.', ['amount' => $amount], ['trip_id' => $trip->id]);
    }

    public function cancelByPassenger(Trip $trip, User $by, ?CancellationReason $reason, ?string $note): void
    {
        $this->move($trip, TripStatus::Cancelled, $by, function (Trip $trip) use ($reason, $note) {
            $trip->cancelled_by = 'passenger';
            $trip->cancellation_reason_id = $reason?->id;
            $trip->cancellation_note = $note;
            $trip->offers()->where('status', OfferStatus::Pending)->update(['status' => OfferStatus::Withdrawn]);
        });
        $this->notifier->send($trip->driver?->user, NotificationTopic::RideRequests, 'rides', 'The passenger cancelled',
            'The ride from :place was cancelled.', ['place' => $trip->pickup_name], ['trip_id' => $trip->id]);
    }

    /** The driver gives the trip back. The search starts again, so the passenger is not left alone. */
    public function cancelByDriver(Trip $trip, Driver $driver, CancellationReason $reason, ?string $note): void
    {
        $this->move($trip, TripStatus::Searching, $driver->user, function (Trip $trip) use ($driver) {
            $trip->offers()->where('driver_id', $driver->id)->update(['status' => OfferStatus::Withdrawn]);
            $trip->driver_id = null;
            $trip->vehicle_id = null;
            $trip->eta_at = null;
            $trip->accepted_at = null;
            $trip->arrived_at = null;
        }, ['reason' => $reason->key, 'note' => $note, 'driver_id' => $driver->id]);

        if ($reason->takes_driver_offline) {
            $this->equipmentProblem($driver, $reason);
        }
        $this->tellPassenger($trip, 'Your driver had to cancel', 'We are looking for another driver now.');
        $this->dispatcher->start($trip);
    }

    public function noShow(Trip $trip, Driver $driver): void
    {
        $wait = (int) AppSetting::valueOf('free_waiting_minutes', 10);
        DB::transaction(function () use ($trip, $driver, $wait) {
            $this->move($trip, TripStatus::Cancelled, $driver->user, function (Trip $trip) use ($wait) {
                if ($trip->status !== TripStatus::Arrived || $trip->arrived_at->gt(now()->subMinutes($wait))) {
                    throw new ApiError('too_early', 'Wait for the free waiting time to end first.', 409);
                }
                $trip->cancelled_by = 'driver';
                $trip->is_no_show = true;
                $trip->cancellation_reason_id = CancellationReason::firstWhere(['audience' => 'driver_cancel', 'key' => 'no_show'])?->id;
            });
            $fee = (float) AppSetting::valueOf('no_show_fee', 0);
            if ($fee > 0) {
                $driver->wallet()->firstOrCreate()->add(WalletTransactionType::WaitingFee, (string) $fee, $trip);
                $trip->forceFill(['waiting_fee' => $fee])->save();
            }
        });
        $this->tellPassenger($trip, 'Your ride was cancelled', 'Your driver waited at :place but could not find you.', ['place' => $trip->pickup_name]);
    }

    /** Locks the trip, runs $before on fresh data, then changes the status. */
    public function move(Trip $trip, TripStatus $status, User $by, ?callable $before = null, array $details = []): void
    {
        DB::transaction(function () use ($trip, $status, $by, $before, $details) {
            $fresh = Trip::lockForUpdate()->findOrFail($trip->id);
            $trip->setRawAttributes($fresh->getAttributes(), true);
            if (! $trip->status->canMoveTo($status)) {
                throw new ApiError('wrong_step', 'This step is not possible now.', 409);
            }
            if ($before) {
                $before($trip);
            }
            $trip->moveTo($status, $by, $details);
        });
    }

    private function drivenKm(Trip $trip): ?float
    {
        $points = $trip->locations()->where('recorded_at', '>=', $trip->started_at)->orderBy('recorded_at')->get();
        if ($points->count() < 10) {
            return null;
        }
        $km = 0;
        for ($i = 1; $i < $points->count(); $i++) {
            $km += RouteEstimator::straightKm((float) $points[$i - 1]->latitude, (float) $points[$i - 1]->longitude, (float) $points[$i]->latitude, (float) $points[$i]->longitude);
        }

        return round($km, 2);
    }

    /** Takes the driver offline. A broken ramp also stops ramp requests until it is turned on again. */
    private function equipmentProblem(Driver $driver, CancellationReason $reason): void
    {
        app(ShiftService::class)->goOffline($driver);
        if (in_array($reason->key, ['ramp', 'equipment'], true)) {
            $vehicle = $driver->activeVehicle;
            $ramp = $vehicle?->features()->where('key', 'ramp')->first();
            if ($ramp) {
                $vehicle->features()->updateExistingPivot($ramp->id, ['is_enabled' => false]);
            }
        }
    }

    private function updateAcceptanceRate(Driver $driver): void
    {
        $last = $driver->offers()->whereIn('status', [OfferStatus::Accepted, OfferStatus::Declined, OfferStatus::Expired, OfferStatus::Withdrawn])
            ->latest('id')->limit(100)->get();
        $accepted = $last->whereIn('status', [OfferStatus::Accepted, OfferStatus::Withdrawn])->count();
        $driver->forceFill(['acceptance_rate' => $last->isEmpty() ? null : round($accepted / $last->count() * 100, 2)])->save();
    }

    private function tellPassenger(Trip $trip, string $title, string $body, array $values = []): void
    {
        $data = ['trip_id' => $trip->id];
        $this->notifier->send($trip->passenger, NotificationTopic::RideRequests, 'rides', $title, $body, $values, $data);
        if ($trip->booked_by_id !== $trip->passenger_id) {
            $this->notifier->send($trip->bookedBy, NotificationTopic::RideRequests, 'rides', $title, $body, $values, $data);
        }
    }
}
