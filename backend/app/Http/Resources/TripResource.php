<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use App\Enums\TripStatus;
use Illuminate\Support\Facades\Storage;

/** @mixin \App\Models\Trip */
class TripResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $user = $request->user();
        $forDriver = $this->driver && $this->driver->user_id === $user->id;
        $ar = app()->getLocale() === 'ar';
        $live = in_array($this->status, TripStatus::active(), true);

        return [
            'id' => $this->id,
            'number' => $this->number,
            'status' => $this->status,
            'scheduled_at' => $this->scheduled_at,
            'vehicle_type' => $this->vehicleType->key,
            'pickup' => ['name' => $this->pickup_name, 'address' => $this->pickup_address, 'latitude' => (float) $this->pickup_latitude, 'longitude' => (float) $this->pickup_longitude],
            'dropoff' => ['name' => $this->dropoff_name, 'address' => $this->dropoff_address, 'latitude' => (float) $this->dropoff_latitude, 'longitude' => (float) $this->dropoff_longitude],
            'needs' => $this->accessibilityOptions->map(fn ($option) => [
                'key' => $option->key,
                'category' => $option->category,
                'name' => $ar ? $option->name_ar : $option->name_en,
                'driver_tip' => $this->when($forDriver, $ar ? $option->driver_tip_ar : $option->driver_tip_en),
            ]),
            'instructions' => $this->instructions,
            'with_companion' => $this->with_companion,
            'with_caregiver' => $this->with_caregiver,
            'estimated_km' => (float) $this->estimated_km,
            'estimated_minutes' => $this->estimated_minutes,
            'estimated_fare' => (float) $this->estimated_fare,
            'eta_at' => $this->eta_at,
            'payment_type' => $this->payment_type,
            'payment_status' => $this->payments->sortByDesc('id')->first()?->status,
            'total_fare' => $this->total_fare === null ? null : (float) $this->total_fare,
            'tip' => (float) $this->tip,
            'service_fee' => $this->when($forDriver, $this->service_fee === null ? null : (float) $this->service_fee),
            'driver_earnings' => $this->when($forDriver, $this->driver_earnings === null ? null : (float) $this->driver_earnings),
            'passenger' => [
                'id' => $this->passenger->id,
                'name' => $this->passenger->name,
                'rating' => $this->passenger->passengerProfile?->rating_average,
                'avatar_url' => $this->passenger->avatar_path ? Storage::disk('public')->url($this->passenger->avatar_path) : null,
            ],
            'booked_by' => $this->booked_by_id === $this->passenger_id ? null : ['id' => $this->bookedBy->id, 'name' => $this->bookedBy->name],
            'driver' => $this->driver ? [
                'id' => $this->driver->id,
                'name' => $this->driver->user->name,
                'avatar_url' => $this->driver->settings?->show_photo !== false && $this->driver->user->avatar_path ? Storage::disk('public')->url($this->driver->user->avatar_path) : null,
                'phone' => $live && $this->driver->settings?->show_phone ? $this->driver->user->phone : null,
                'rating' => $this->driver->rating_average,
                'trips_count' => $this->driver->trips_count,
                'languages' => $this->driver->languages->pluck('language'),
                'location' => $live && $this->driver->latitude ? ['latitude' => (float) $this->driver->latitude, 'longitude' => (float) $this->driver->longitude, 'at' => $this->driver->located_at] : null,
            ] : null,
            'vehicle' => $this->vehicle ? [
                'make_model' => $this->vehicle->make_model, 'color' => $this->vehicle->color, 'plate_number' => $this->vehicle->plate_number,
            ] : null,
            'checks' => $this->checks->pluck('step'),
            'my_rating' => $this->ratings->firstWhere('rater_id', $user->id)?->stars,
            'is_no_show' => $this->is_no_show,
            'cancelled_by' => $this->cancelled_by,
            'cancellation_reason' => $this->cancellationReason ? ($ar ? $this->cancellationReason->name_ar : $this->cancellationReason->name_en) : null,
            'created_at' => $this->created_at,
            'accepted_at' => $this->accepted_at,
            'arrived_at' => $this->arrived_at,
            'started_at' => $this->started_at,
            'completed_at' => $this->completed_at,
            'cancelled_at' => $this->cancelled_at,
        ];
    }
}
