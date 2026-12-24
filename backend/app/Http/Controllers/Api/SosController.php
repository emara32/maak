<?php

namespace App\Http\Controllers\Api;

use App\Contracts\SmsSender;
use App\Http\Controllers\Controller;
use App\Http\Resources\SosResource;
use App\Models\SosAlert;
use App\Models\Trip;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * Tells the safety team and the trusted contacts. It does NOT call the police or an ambulance:
 * the app must also show the emergency numbers so the person can call.
 */
class SosController extends Controller
{
    public function store(Request $request, SmsSender $sms): JsonResponse
    {
        $input = $request->validate([
            'latitude' => ['nullable', 'required_with:longitude', 'numeric', 'between:-90,90'],
            'longitude' => ['nullable', 'required_with:latitude', 'numeric', 'between:-180,180'],
            'address' => ['nullable', 'string', 'max:255'],
        ]);
        $me = $this->me();
        $open = $me->sosAlerts()->where('status', '!=', 'resolved')->whereNull('safe_at')->latest('id')->first();
        if ($open) {
            // Pressed again: update the place, and do not send the messages twice.
            $open->update($input);

            return $this->data(SosResource::make($open->fresh()));
        }

        $trip = Trip::active()->where(fn ($q) => $q->where('passenger_id', $me->id)->orWhere('booked_by_id', $me->id)->when($me->driver, fn ($q) => $q->orWhere('driver_id', $me->driver->id)))->latest('id')->first();
        $alert = DB::transaction(function () use ($me, $trip, $input) {
            $alert = $me->sosAlerts()->create($input + ['trip_id' => $trip?->id]);
            foreach ($me->trustedContacts()->where('notify_on_sos', true)->orderByDesc('is_primary')->get() as $contact) {
                $alert->contacts()->create(['trusted_contact_id' => $contact->id, 'name' => $contact->name, 'phone' => $contact->phone]);
            }

            return $alert;
        });

        $place = $alert->latitude === null ? ($alert->address ?? '-') : "https://maps.google.com/?q={$alert->latitude},{$alert->longitude}";
        foreach ($alert->contacts as $contact) {
            try {
                $sms->send($contact->phone, __(':name needs help and pressed SOS in MA\'AK. Location: :place', ['name' => $me->name, 'place' => $place]));
                $contact->update(['notified_at' => now()]);
            } catch (Throwable $e) {
                report($e); // One failed message must not stop the others.
            }
        }
        Log::critical("SOS {$alert->number} from user {$me->id}");

        return $this->data(SosResource::make($alert->fresh()), 201);
    }

    public function show(SosAlert $alert): JsonResponse
    {
        abort_unless($alert->user_id === $this->me()->id || $this->me()->isStaff(), 404);

        return $this->data(SosResource::make($alert));
    }

    /** "I am safe now". The safety team still closes the alert. */
    public function safe(SosAlert $alert): JsonResponse
    {
        abort_unless($alert->user_id === $this->me()->id, 404);
        $alert->update(['safe_at' => $alert->safe_at ?? now()]);

        return $this->data(SosResource::make($alert->fresh()));
    }
}
