<?php

namespace App\Http\Controllers\Api;

use App\Contracts\SmsSender;
use App\Enums\TripStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Models\Trip;
use App\Models\TripShare;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class TripShareController extends Controller
{
    public function store(Request $request, Trip $trip, SmsSender $sms): JsonResponse
    {
        $me = $this->me();
        abort_unless($trip->hasPassengerSide($me) || $trip->driver?->user_id === $me->id, 404);
        if (! in_array($trip->status, TripStatus::active(), true)) {
            throw new ApiError('trip_not_active', 'You can share a trip while it is going on.', 409);
        }
        $input = $request->validate(['contact_ids' => ['nullable', 'array', 'max:10'], 'contact_ids.*' => ['integer'], 'minutes' => ['nullable', 'integer', 'between:5,1440']]);
        $contacts = $me->trustedContacts()->whereIn('id', $input['contact_ids'] ?? [])->get();

        $share = $trip->shares()->create([
            'user_id' => $me->id, 'token' => Str::random(40),
            'expires_at' => isset($input['minutes']) ? now()->addMinutes((int) $input['minutes']) : null,
        ]);
        $share->contacts()->sync($contacts->pluck('id'));
        $url = config('maak.share_url').$share->token;
        foreach ($contacts as $contact) {
            $sms->send($contact->phone, __(':name shared a MA\'AK trip with you: :url', ['name' => $me->name, 'url' => $url]));
        }

        return $this->data(['id' => $share->id, 'url' => $url, 'expires_at' => $share->expires_at, 'sent_to' => $contacts->pluck('name')], 201);
    }

    public function stop(Trip $trip, int $share): JsonResponse
    {
        $trip->shares()->where('user_id', $this->me()->id)->findOrFail($share)->update(['stopped_at' => now()]);

        return $this->done('Sharing stopped.');
    }

    /** Open to anyone who has the link. It shows only what helps to follow the trip. */
    public function show(string $token): JsonResponse
    {
        $share = TripShare::where('token', $token)->whereNull('stopped_at')
            ->where(fn ($q) => $q->whereNull('expires_at')->orWhere('expires_at', '>', now()))->firstOrFail();
        $trip = $share->trip;
        if (! in_array($trip->status, TripStatus::active(), true)) {
            return $this->data(['status' => $trip->status, 'ended' => true]);
        }

        return $this->data([
            'status' => $trip->status, 'ended' => false, 'shared_by' => strtok($share->user->name, ' '),
            'driver' => strtok($trip->driver->user->name, ' '),
            'vehicle' => $trip->vehicle->only(['make_model', 'color', 'plate_number']),
            'dropoff' => ['name' => $trip->dropoff_name, 'latitude' => (float) $trip->dropoff_latitude, 'longitude' => (float) $trip->dropoff_longitude],
            'location' => ['latitude' => (float) $trip->driver->latitude, 'longitude' => (float) $trip->driver->longitude, 'at' => $trip->driver->located_at],
            'eta_at' => $trip->eta_at,
        ]);
    }
}
