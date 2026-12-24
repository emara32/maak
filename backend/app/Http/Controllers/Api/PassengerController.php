<?php

namespace App\Http\Controllers\Api;

use App\Contracts\PaymentGateway;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\CaregiverLinkResource;
use App\Models\AccessibilityOption;
use App\Models\CaregiverLink;
use App\Models\User;
use App\Enums\NotificationTopic;
use App\Services\Notifier;
use App\Support\Phone;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/** The accessibility profile, places, contacts, payment methods and caregivers of a person. */
class PassengerController extends Controller
{
    private const PERMISSIONS = ['can_book', 'can_track', 'can_edit_preferences', 'can_view_trips', 'can_view_contacts'];

    public function profile(Request $request, ?User $passenger = null): JsonResponse
    {
        $user = $this->subject($passenger, $request->isMethod('put') ? 'can_edit_preferences' : 'can_book');
        $profile = $user->passengerProfile()->firstOrCreate();
        if ($request->isMethod('put')) {
            $input = $request->validate([
                'needs' => ['present', 'array'],
                'needs.*' => ['string', Rule::exists('accessibility_options', 'key')->where('is_active', true)],
                'notes' => ['nullable', 'string', 'max:1000'],
            ]);
            $profile->accessibilityOptions()->sync(AccessibilityOption::whereIn('key', $input['needs'])->pluck('id'));
            if (array_key_exists('notes', $input)) {
                $profile->update(['accessibility_notes' => $input['notes']]);
            }
        }

        return $this->data([
            'needs' => $profile->accessibilityOptions()->pluck('key'), 'notes' => $profile->accessibility_notes,
            'rating' => $profile->rating_average, 'rating_count' => $profile->rating_count, 'trips_count' => $profile->trips_count,
        ]);
    }

    public function places(): JsonResponse
    {
        return $this->data($this->me()->savedPlaces()->oldest('id')->get()->map(fn ($place) => $this->place($place)));
    }

    /** The last places the person went to, for the search screen. */
    public function recentPlaces(): JsonResponse
    {
        return $this->data($this->me()->trips()->latest('id')->limit(30)->get()
            ->unique(fn ($trip) => round((float) $trip->dropoff_latitude, 4).','.round((float) $trip->dropoff_longitude, 4))->take(5)->values()
            ->map(fn ($trip) => ['name' => $trip->dropoff_name, 'address' => $trip->dropoff_address, 'latitude' => (float) $trip->dropoff_latitude, 'longitude' => (float) $trip->dropoff_longitude]));
    }

    public function savePlace(Request $request, ?int $place = null): JsonResponse
    {
        $need = $place ? 'sometimes' : 'required';
        $input = $request->validate([
            'type' => [$need, 'in:home,work,favorite'],
            'name' => [$need, 'string', 'max:100'],
            'address' => [$need, 'string', 'max:255'],
            'latitude' => [$need, 'numeric', 'between:-90,90'],
            'longitude' => [$need, 'numeric', 'between:-180,180'],
        ]);
        $row = $place ? $this->me()->savedPlaces()->findOrFail($place) : $this->me()->savedPlaces()->make();

        // One home and one work: a new one replaces the old one.
        if (! $place && $input['type'] !== 'favorite') {
            $row = $this->me()->savedPlaces()->firstOrNew(['type' => $input['type']]);
        }
        $row->fill($input)->save();

        return $this->data($this->place($row), $place ? 200 : 201);
    }

    public function deletePlace(int $place): JsonResponse
    {
        $this->me()->savedPlaces()->findOrFail($place)->delete();

        return $this->done();
    }

    public function contacts(Request $request, ?User $passenger = null): JsonResponse
    {
        return $this->data($this->subject($passenger, 'can_view_contacts')->trustedContacts()->orderByDesc('is_primary')->oldest('id')->get()->map(fn ($row) => $this->contact($row)));
    }

    public function saveContact(Request $request, ?int $contact = null): JsonResponse
    {
        if ($request->has('phone')) {
            $request->merge(['phone' => Phone::normalize($request->input('phone'))]);
        }
        $user = $this->me();
        $need = $contact ? 'sometimes' : 'required';
        $input = $request->validate([
            'name' => [$need, 'string', 'max:100'],
            'phone' => [$need, 'regex:'.Phone::PATTERN, Rule::unique('trusted_contacts')->where('user_id', $user->id)->ignore($contact)],
            'relationship' => ['nullable', 'string', 'max:30'],
            'is_primary' => ['sometimes', 'boolean'],
            'notify_on_sos' => ['sometimes', 'boolean'],
            'notify_on_trip_start' => ['sometimes', 'boolean'],
        ]);
        if (! $contact && $user->trustedContacts()->count() >= 10) {
            throw new ApiError('too_many', 'You can add up to 10 contacts.', 409);
        }
        $row = DB::transaction(function () use ($user, $contact, $input) {
            if ($input['is_primary'] ?? false) {
                $user->trustedContacts()->update(['is_primary' => false]);
            }
            $row = $contact ? $user->trustedContacts()->findOrFail($contact) : $user->trustedContacts()->make();
            $row->fill($input)->save();

            return $row;
        });

        return $this->data($this->contact($row), $contact ? 200 : 201);
    }

    public function deleteContact(int $contact): JsonResponse
    {
        $this->me()->trustedContacts()->findOrFail($contact)->delete();

        return $this->done();
    }

    public function paymentMethods(): JsonResponse
    {
        return $this->data($this->me()->paymentMethods()->orderByDesc('is_default')->oldest('id')->get()->map(fn ($row) => $this->method($row)));
    }

    public function addPaymentMethod(Request $request, PaymentGateway $gateway): JsonResponse
    {
        // The app sends the token from the payment company. A card number must never reach this server.
        $input = $request->validate(['type' => ['required', 'in:card,wallet'], 'token' => ['required', 'string', 'max:500', 'not_regex:/^\d[\d\s-]{11,22}$/'], 'is_default' => ['sometimes', 'boolean']]);
        $card = $gateway->verifyToken($input['type'], $input['token']);
        $user = $this->me();
        $row = DB::transaction(function () use ($user, $input, $card, $gateway) {
            $default = ($input['is_default'] ?? false) || ! $user->paymentMethods()->exists();
            if ($default) {
                $user->paymentMethods()->update(['is_default' => false]);
            }

            return $user->paymentMethods()->create([
                'type' => $input['type'], 'brand' => $card['brand'], 'last_four' => $card['last_four'], 'expiry_month' => $card['expiry_month'],
                'expiry_year' => $card['expiry_year'], 'gateway' => $gateway->name(), 'gateway_token' => $card['token'], 'is_default' => $default,
            ]);
        });

        return $this->data($this->method($row), 201);
    }

    public function defaultPaymentMethod(int $method): JsonResponse
    {
        $row = $this->me()->paymentMethods()->findOrFail($method);
        DB::transaction(function () use ($row) {
            $this->me()->paymentMethods()->update(['is_default' => false]);
            $this->me()->paymentMethods()->whereKey($row->id)->update(['is_default' => true]);
        });

        return $this->paymentMethods();
    }

    public function deletePaymentMethod(int $method): JsonResponse
    {
        $this->me()->paymentMethods()->findOrFail($method)->delete();

        return $this->done();
    }

    public function caregivers(): JsonResponse
    {
        $me = $this->me()->id;

        return $this->data(CaregiverLinkResource::collection(CaregiverLink::where(fn ($q) => $q->where('passenger_id', $me)->orWhere('caregiver_id', $me))
            ->where('status', '!=', 'revoked')->with(['passenger', 'caregiver'])->get()));
    }

    /** A passenger asks someone who has an account to be their caregiver. */
    public function inviteCaregiver(Request $request, Notifier $notifier): JsonResponse
    {
        $request->merge(['phone' => Phone::normalize($request->input('phone'))]);
        $input = $request->validate(['phone' => ['required', 'regex:'.Phone::PATTERN], ...array_fill_keys(self::PERMISSIONS, ['sometimes', 'boolean'])]);
        $caregiver = User::where('phone', $input['phone'])->whereNotNull('phone_verified_at')->first();
        if (! $caregiver || $caregiver->is($this->me())) {
            throw new ApiError('person_not_found', 'No MA\'AK account uses this phone number.', 404);
        }

        unset($input['phone']);
        $link = CaregiverLink::firstOrNew(['passenger_id' => $this->me()->id, 'caregiver_id' => $caregiver->id]);
        if ($link->status !== 'active') {
            $link->fill($input + ['status' => 'pending', 'accepted_at' => null, 'revoked_at' => null])->save();
            $notifier->send($caregiver, NotificationTopic::Verification, 'account', 'Caregiver request', ':name wants you to be their caregiver.', ['name' => $this->me()->name]);
        }

        return $this->data(CaregiverLinkResource::make($link->fresh()), 201);
    }

    /** The caregiver accepts, or the passenger changes what the caregiver may do. */
    public function updateCaregiver(Request $request, CaregiverLink $link): JsonResponse
    {
        $me = $this->me()->id;
        abort_unless(in_array($me, [$link->passenger_id, $link->caregiver_id], true) && $link->status !== 'revoked', 404);
        if ($link->caregiver_id === $me) {
            $request->validate(['accept' => ['required', 'accepted']]);
            $link->update(['status' => 'active', 'accepted_at' => $link->accepted_at ?? now()]);
        } else {
            $link->update($request->validate(array_fill_keys(self::PERMISSIONS, ['sometimes', 'boolean'])));
        }

        return $this->data(CaregiverLinkResource::make($link->fresh()));
    }

    public function removeCaregiver(CaregiverLink $link): JsonResponse
    {
        abort_unless(in_array($this->me()->id, [$link->passenger_id, $link->caregiver_id], true), 404);
        $link->update(['status' => 'revoked', 'revoked_at' => now()]);

        return $this->done();
    }

    /** The person asked about: me, or a passenger who gave me this permission. */
    private function subject(?User $passenger, string $permission): User
    {
        $me = $this->me();
        if (! $passenger?->exists || $passenger->is($me)) {
            return $me;
        }
        $allowed = $me->passengerLinks()->where(['passenger_id' => $passenger->id, 'status' => 'active', $permission => true])->exists();

        return $allowed ? $passenger : throw new ApiError('not_allowed', 'You are not allowed to do this.', 403);
    }

    private function place(object $row): array
    {
        return ['id' => $row->id, 'type' => $row->type, 'name' => $row->name, 'address' => $row->address, 'latitude' => (float) $row->latitude, 'longitude' => (float) $row->longitude];
    }

    private function contact(object $row): array
    {
        return $row->only(['id', 'name', 'phone', 'relationship', 'is_primary', 'notify_on_sos', 'notify_on_trip_start']);
    }

    private function method(object $row): array
    {
        return $row->only(['id', 'type', 'brand', 'last_four', 'expiry_month', 'expiry_year', 'is_default']);
    }
}
