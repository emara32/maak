<?php

namespace App\Http\Controllers\Api;

use App\Enums\PaymentStatus;
use App\Enums\PaymentType;
use App\Enums\TripStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\TripResource;
use App\Models\AccessibilityOption;
use App\Models\CancellationReason;
use App\Models\Trip;
use App\Models\User;
use App\Models\VehicleType;
use App\Services\Dispatcher;
use App\Services\FareCalculator;
use App\Services\RouteEstimator;
use App\Services\TripService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/** Trips from the side of the passenger, or of the caregiver who books for them. */
class TripController extends Controller
{
    public function __construct(private RouteEstimator $routes, private FareCalculator $fares, private TripService $trips) {}

    /** The price of each ride type, before booking. */
    public function estimate(Request $request): JsonResponse
    {
        $input = $request->validate($this->pointRules());
        $route = $this->routes->between(...$this->points($input));
        $ar = app()->getLocale() === 'ar';

        return $this->data(['km' => $route['km'], 'minutes' => $route['minutes'], 'options' => VehicleType::where(['is_active' => true, 'is_bookable' => true])->orderBy('sort_order')->get()->map(fn ($type) => [
            'vehicle_type' => $type->key, 'name' => $ar ? $type->name_ar : $type->name_en, 'description' => $ar ? $type->description_ar : $type->description_en,
            'is_accessible' => $type->is_accessible, 'fare' => $this->fares->quote($type, $route['km'], $route['minutes'])['total'],
        ])]);
    }

    public function store(Request $request, Dispatcher $dispatcher): JsonResponse
    {
        $input = $request->validate([
            ...$this->pointRules(),
            'pickup.name' => ['required', 'string', 'max:255'],
            'pickup.address' => ['nullable', 'string', 'max:255'],
            'dropoff.name' => ['required', 'string', 'max:255'],
            'dropoff.address' => ['nullable', 'string', 'max:255'],
            'vehicle_type' => ['required', Rule::exists('vehicle_types', 'key')->where('is_active', true)->where('is_bookable', true)],
            'passenger_id' => ['nullable', 'integer'],
            'scheduled_at' => ['nullable', 'date', 'after:+29 minutes', 'before:+30 days'],
            'needs' => ['nullable', 'array'],
            'needs.*' => ['string', Rule::exists('accessibility_options', 'key')->where('is_active', true)],
            'instructions' => ['nullable', 'string', 'max:500'],
            'with_companion' => ['sometimes', 'boolean'],
            'with_caregiver' => ['sometimes', 'boolean'],
            'payment_type' => ['required', Rule::enum(PaymentType::class)],
            'payment_method_id' => ['nullable', 'required_unless:payment_type,cash', 'integer'],
        ]);

        $me = $this->me();
        if (! $me->phone_verified_at) {
            throw new ApiError('phone_not_verified', 'Confirm your phone number before you book.', 403);
        }
        $passenger = $this->passenger($input['passenger_id'] ?? null);
        $type = VehicleType::firstWhere('key', $input['vehicle_type']);
        $method = null;
        if ($input['payment_type'] !== 'cash') {
            $method = $me->paymentMethods()->where('type', $input['payment_type'])->find($input['payment_method_id'])
                ?? throw new ApiError('payment_method_missing', 'Choose a payment method that you saved.');
        }

        // Without a list, the needs come from the accessibility profile.
        $needs = isset($input['needs'])
            ? AccessibilityOption::whereIn('key', $input['needs'])->get()
            : ($passenger->passengerProfile?->accessibilityOptions ?? collect());
        if (! $type->is_accessible && $needs->contains(fn ($need) => in_array($need->vehicleFeature?->key, ['ramp', 'lift', 'straps'], true))) {
            throw new ApiError('needs_accessible_vehicle', 'These needs require an accessible vehicle.');
        }

        $route = $this->routes->between(...$this->points($input));
        $fare = $this->fares->quote($type, $route['km'], $route['minutes']);
        $scheduled = $input['scheduled_at'] ?? null;

        $trip = DB::transaction(function () use ($input, $me, $passenger, $type, $method, $needs, $route, $fare, $scheduled) {
            User::lockForUpdate()->findOrFail($passenger->id);
            if (! $scheduled && $passenger->trips()->whereIn('status', [TripStatus::Searching, ...TripStatus::active()])->exists()) {
                throw new ApiError('already_on_trip', 'Finish your current trip first.', 409);
            }

            $trip = new Trip([
                'passenger_id' => $passenger->id, 'booked_by_id' => $me->id, 'vehicle_type_id' => $type->id, 'scheduled_at' => $scheduled,
                'pickup_name' => $input['pickup']['name'], 'pickup_address' => $input['pickup']['address'] ?? null,
                'pickup_latitude' => $input['pickup']['latitude'], 'pickup_longitude' => $input['pickup']['longitude'],
                'dropoff_name' => $input['dropoff']['name'], 'dropoff_address' => $input['dropoff']['address'] ?? null,
                'dropoff_latitude' => $input['dropoff']['latitude'], 'dropoff_longitude' => $input['dropoff']['longitude'],
                'instructions' => $input['instructions'] ?? null, 'with_companion' => $input['with_companion'] ?? false, 'with_caregiver' => $input['with_caregiver'] ?? false,
                'estimated_km' => $route['km'], 'estimated_minutes' => $route['minutes'], 'estimated_fare' => $fare['total'],
                'payment_type' => $input['payment_type'], 'payment_method_id' => $method?->id,
            ]);
            $trip->forceFill([
                'status' => $scheduled ? TripStatus::Scheduled : TripStatus::Searching,
                'base_fare' => $fare['base_fare'], 'distance_fare' => $fare['distance_fare'], 'time_fare' => $fare['time_fare'], 'booking_fee' => $fare['booking_fee'],
            ])->save();
            $trip->accessibilityOptions()->sync($needs->pluck('id'));
            $trip->events()->create(['status' => $trip->status, 'user_id' => $me->id]);

            return $trip;
        });
        if (! $scheduled) {
            $dispatcher->start($trip);
        }

        return $this->data(TripResource::make($trip->fresh()), 201);
    }

    public function index(Request $request)
    {
        $input = $request->validate(['filter' => ['nullable', 'in:upcoming,completed,cancelled'], 'passenger_id' => ['nullable', 'integer']]);
        $me = $this->me()->id;
        $passenger = $input['passenger_id'] ?? null;
        if ($passenger && $passenger != $me && ! $this->me()->passengerLinks()->where(['passenger_id' => $passenger, 'status' => 'active', 'can_view_trips' => true])->exists()) {
            throw new ApiError('not_allowed', 'You are not allowed to do this.', 403);
        }

        return TripResource::collection(Trip::query()
            ->when($passenger, fn ($q) => $q->where('passenger_id', $passenger), fn ($q) => $q->where(fn ($q) => $q->where('passenger_id', $me)->orWhere('booked_by_id', $me)))
            ->when($input['filter'] ?? null, fn ($q, $filter) => match ($filter) {
                'completed' => $q->where('status', TripStatus::Completed),
                'cancelled' => $q->whereIn('status', [TripStatus::Cancelled, TripStatus::NoDriver]),
                'upcoming' => $q->whereIn('status', [TripStatus::Scheduled, TripStatus::Searching, ...TripStatus::active()]),
            })
            ->with(self::RELATIONS)->latest('id')->paginate($this->perPage()));
    }

    public const RELATIONS = ['vehicleType', 'accessibilityOptions', 'passenger.passengerProfile', 'bookedBy', 'driver.user', 'driver.settings', 'driver.languages', 'vehicle', 'checks', 'ratings', 'payments', 'cancellationReason'];

    /** The trip that is going on now, or null. The app asks for this when it opens. */
    public function current(Dispatcher $dispatcher): JsonResponse
    {
        $me = $this->me()->id;
        $trip = Trip::where(fn ($q) => $q->where('passenger_id', $me)->orWhere('booked_by_id', $me))
            ->whereIn('status', [TripStatus::Searching, ...TripStatus::active()])->latest('id')->first();
        if ($trip?->status === TripStatus::Searching) {
            $dispatcher->advance($trip);
        }

        return $this->data($trip ? TripResource::make($trip) : null);
    }

    /** While searching, each call also moves the search forward. */
    public function show(Trip $trip, Dispatcher $dispatcher): JsonResponse
    {
        abort_unless($trip->isVisibleTo($this->me()), 404);
        if ($trip->status === TripStatus::Searching) {
            $dispatcher->advance($trip);
        }

        return $this->data(TripResource::make($trip));
    }

    public function cancel(Request $request, Trip $trip): JsonResponse
    {
        $this->mine($trip);
        $input = $request->validate(['reason' => ['nullable', Rule::exists('cancellation_reasons', 'key')->where('audience', 'passenger_cancel')], 'note' => ['nullable', 'string', 'max:500']]);
        $reason = isset($input['reason']) ? CancellationReason::firstWhere(['audience' => 'passenger_cancel', 'key' => $input['reason']]) : null;
        $this->trips->cancelByPassenger($trip, $this->me(), $reason, $input['note'] ?? null);

        return $this->data(TripResource::make($trip->fresh()));
    }

    public function receipt(Trip $trip): JsonResponse
    {
        $this->mine($trip);
        if ($trip->status !== TripStatus::Completed) {
            throw new ApiError('no_receipt', 'The receipt is ready when the trip ends.', 409);
        }
        $fare = $trip->payments()->oldest('id')->first();

        return $this->data([
            'trip_number' => $trip->number, 'date' => $trip->completed_at, 'driver' => $trip->driver->user->name,
            'pickup' => $trip->pickup_name, 'dropoff' => $trip->dropoff_name, 'km' => (float) $trip->actual_km, 'minutes' => $trip->actual_minutes,
            'base_fare' => (float) $trip->base_fare, 'distance_fare' => (float) $trip->distance_fare, 'time_fare' => (float) $trip->time_fare,
            'booking_fee' => (float) $trip->booking_fee, 'accessibility_fee' => (float) $trip->accessibility_fee,
            'total_fare' => (float) $trip->total_fare, 'tip' => (float) $trip->tip, 'total_paid' => round((float) $trip->total_fare + (float) $trip->tip, 2), 'currency' => 'EGP',
            'payment' => ['type' => $trip->payment_type, 'status' => $fare?->status, 'brand' => $fare?->paymentMethod?->brand, 'last_four' => $fare?->paymentMethod?->last_four, 'reference' => $fare?->gateway_reference],
        ]);
    }

    /** Pays again after a card or wallet payment failed. */
    public function pay(Request $request, Trip $trip): JsonResponse
    {
        $this->mine($trip);
        $method = $this->me()->paymentMethods()->findOrFail($request->validate(['payment_method_id' => ['required', 'integer']])['payment_method_id']);
        $payment = $trip->payments()->where('status', PaymentStatus::Failed)->oldest('id')->first();
        if (! $payment || $trip->payments()->where('status', PaymentStatus::Paid)->exists()) {
            throw new ApiError('nothing_to_pay', 'This trip is already paid.', 409);
        }
        // Only one request can take the failed payment, so nobody is charged twice.
        if (! $payment->newQuery()->whereKey($payment->id)->where('status', PaymentStatus::Failed)->update(['status' => PaymentStatus::Pending])) {
            throw new ApiError('nothing_to_pay', 'This trip is already paid.', 409);
        }
        $payment->refresh()->update(['payment_method_id' => $method->id, 'type' => $method->type]);
        if (! $this->trips->charge($payment->fresh())) {
            throw new ApiError('payment_failed', 'The payment did not go through. Try another payment method.', 402);
        }

        return $this->receipt($trip->fresh());
    }

    public function tip(Request $request, Trip $trip): JsonResponse
    {
        $this->mine($trip);
        $input = $request->validate(['amount' => ['required', 'numeric', 'decimal:0,2', 'min:1', 'max:1000'], 'payment_method_id' => ['required', 'integer']]);
        $this->trips->tip($trip, $this->me()->paymentMethods()->findOrFail($input['payment_method_id']), (float) $input['amount']);

        return $this->receipt($trip->fresh());
    }

    private function mine(Trip $trip): void
    {
        abort_unless($trip->hasPassengerSide($this->me()), 404);
    }

    private function passenger(?int $id): User
    {
        $me = $this->me();
        if (! $id || $id === $me->id) {
            return $me;
        }
        $link = $me->passengerLinks()->where(['passenger_id' => $id, 'status' => 'active', 'can_book' => true])->first();

        return $link?->passenger ?? throw new ApiError('not_allowed', 'You are not allowed to book for this person.', 403);
    }

    private function pointRules(): array
    {
        return [
            'pickup' => ['required', 'array'], 'dropoff' => ['required', 'array'],
            'pickup.latitude' => ['required', 'numeric', 'between:-90,90'], 'pickup.longitude' => ['required', 'numeric', 'between:-180,180'],
            'dropoff.latitude' => ['required', 'numeric', 'between:-90,90'], 'dropoff.longitude' => ['required', 'numeric', 'between:-180,180'],
        ];
    }

    /** @return list<float> */
    private function points(array $input): array
    {
        return [(float) $input['pickup']['latitude'], (float) $input['pickup']['longitude'], (float) $input['dropoff']['latitude'], (float) $input['dropoff']['longitude']];
    }
}
