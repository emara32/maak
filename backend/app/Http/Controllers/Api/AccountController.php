<?php

namespace App\Http\Controllers\Api;

use App\Enums\CodePurpose;
use App\Enums\NotificationTopic;
use App\Enums\UserStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\Device;
use App\Models\Trip;
use App\Models\User;
use App\Services\CodeService;
use App\Services\ShiftService;
use App\Support\Phone;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class AccountController extends Controller
{
    public function __construct(private CodeService $codes) {}

    public function show(): JsonResponse
    {
        return $this->data(UserResource::make($this->me()));
    }

    public function update(Request $request): JsonResponse
    {
        $this->me()->update($request->validate([
            'name' => ['sometimes', 'string', 'max:100'],
            'username' => ['sometimes', 'nullable', 'alpha_dash:ascii', 'min:3', 'max:50', Rule::unique('users')->ignore($this->me()->id)],
            'date_of_birth' => ['sometimes', 'nullable', 'date', 'before:today', 'after:1900-01-01'],
        ]));

        return $this->show();
    }

    public function avatar(Request $request): JsonResponse
    {
        $request->validate(['photo' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120']]);
        $old = $this->me()->avatar_path;
        $this->me()->update(['avatar_path' => $request->file('photo')->store('avatars', 'public')]);
        if ($old) {
            Storage::disk('public')->delete($old);
        }

        return $this->show();
    }

    public function password(Request $request): JsonResponse
    {
        $user = $this->me();
        $input = $request->validate([
            'current_password' => [Rule::requiredIf($user->password !== null), 'string'],
            'password' => ['required', 'confirmed', Password::min(8)],
        ]);
        $this->confirmPassword($user, $input['current_password'] ?? null);
        $user->update(['password' => $input['password'], 'password_changed_at' => now()]);
        $this->signOutOthers($user);

        return $this->done('Your password was changed.');
    }

    /** Sends a code to confirm the phone or email now in the account, or a new one. */
    public function sendCode(Request $request): JsonResponse
    {
        [$channel, $destination] = $this->destination($request);
        $this->codes->send($this->me(), $channel === 'phone' ? CodePurpose::ChangePhone : CodePurpose::ChangeEmail, $destination);

        return $this->done('We sent you a code.');
    }

    public function confirmCode(Request $request): JsonResponse
    {
        $code = $request->validate(['code' => ['required', 'digits:6']])['code'];
        [$channel, $destination] = $this->destination($request);
        $user = $this->me();

        // The first code after sign-up is saved under its own purpose.
        $signUp = $channel === 'phone' && $user->phone === $destination && ! $user->phone_verified_at
            && $user->hasMany(\App\Models\VerificationCode::class)->where(['purpose' => CodePurpose::SignUp, 'destination' => $destination])->whereNull('used_at')->where('expires_at', '>', now())->exists();
        $purpose = $signUp ? CodePurpose::SignUp : ($channel === 'phone' ? CodePurpose::ChangePhone : CodePurpose::ChangeEmail);
        $this->codes->check($user, $purpose, $destination, $code);
        $user->forceFill([$channel => $destination, $channel.'_verified_at' => now()])->save();

        return $this->show();
    }

    public function settings(Request $request): JsonResponse
    {
        $settings = $this->me()->settings()->firstOrCreate();
        if ($request->isMethod('patch')) {
            $flags = ['high_contrast', 'reduce_animations', 'screen_reader_support', 'voice_guidance', 'spoken_notifications', 'visual_notifications', 'larger_touch_targets', 'extended_interaction_time', 'simplified_navigation'];
            $settings->update($request->validate([
                'locale' => ['sometimes', 'in:ar,en'],
                'theme' => ['sometimes', 'in:light,dark,system'],
                'text_size' => ['sometimes', 'in:small,default,large,extra_large'],
                'voice_speed' => ['sometimes', 'in:slow,normal,fast'],
                'communication_mode' => ['sometimes', 'nullable', 'in:text,speech_to_text,text_to_speech,visual'],
                ...array_fill_keys($flags, ['sometimes', 'boolean']),
            ]));
        }

        return $this->data(collect($settings->fresh())->except(['id', 'user_id', 'created_at', 'updated_at']));
    }

    public function notificationPreferences(Request $request): JsonResponse
    {
        if ($request->isMethod('put')) {
            $topics = array_column(NotificationTopic::cases(), 'value');
            $input = $request->validate(['topics' => ['required', 'array:'.implode(',', $topics)], 'topics.*' => ['boolean']]);
            foreach ($input['topics'] as $topic => $enabled) {
                $this->me()->notificationPreferences()->updateOrCreate(['topic' => $topic], ['enabled' => $enabled]);
            }
        }
        $saved = $this->me()->notificationPreferences()->get()->mapWithKeys(fn ($row) => [$row->topic->value => $row->enabled]);

        return $this->data(collect(NotificationTopic::cases())->mapWithKeys(fn ($topic) => [$topic->value => $saved[$topic->value] ?? true]));
    }

    public function startTwoFactor(Request $request): JsonResponse
    {
        $method = $request->validate(['method' => ['required', 'in:sms,email']])['method'];
        $user = $this->me();
        if ($method === 'sms' ? ! $user->phone_verified_at : ! $user->email_verified_at) {
            throw new ApiError('not_verified', 'Confirm your phone or email first.', 409);
        }
        $this->codes->send($user, CodePurpose::TwoFactor, $method === 'sms' ? $user->phone : $user->email);

        return $this->done('We sent you a code.');
    }

    public function confirmTwoFactor(Request $request): JsonResponse
    {
        $input = $request->validate(['method' => ['required', 'in:sms,email'], 'code' => ['required', 'digits:6']]);
        $user = $this->me();
        $this->codes->check($user, CodePurpose::TwoFactor, (string) ($input['method'] === 'sms' ? $user->phone : $user->email), $input['code']);

        $backup = collect(range(1, 8))->map(fn () => Str::lower(Str::random(4).'-'.Str::random(4)));
        $user->forceFill([
            'two_factor_method' => $input['method'],
            'two_factor_backup_codes' => $backup->map(fn ($code) => hash('sha256', $code))->all(),
        ])->save();

        return $this->data(['two_factor' => $input['method'], 'backup_codes' => $backup]);
    }

    public function stopTwoFactor(Request $request): JsonResponse
    {
        $this->confirmPassword($this->me(), $request->input('password'));
        $this->me()->forceFill(['two_factor_method' => null, 'two_factor_backup_codes' => null])->save();

        return $this->done();
    }

    public function devices(): JsonResponse
    {
        $current = $this->me()->currentAccessToken()->id;

        return $this->data($this->me()->devices()->whereNull('signed_out_at')->latest('last_active_at')->get()->map(fn (Device $device) => [
            'id' => $device->id, 'name' => $device->name, 'app' => $device->app, 'platform' => $device->platform,
            'last_active_at' => $device->last_active_at, 'is_current' => $device->access_token_id === $current,
        ]));
    }

    public function updateDevice(Request $request): JsonResponse
    {
        $input = $request->validate(['push_token' => ['sometimes', 'nullable', 'string', 'max:255'], 'app_version' => ['sometimes', 'string', 'max:20']]);
        if (! empty($input['push_token'])) {
            Device::where('push_token', $input['push_token'])->update(['push_token' => null]);
        }
        $this->me()->devices()->where('access_token_id', $this->me()->currentAccessToken()->id)->update($input);

        return $this->done();
    }

    public function signOutDevice(int $device): JsonResponse
    {
        $row = $this->me()->devices()->whereNull('signed_out_at')->findOrFail($device);
        $this->me()->tokens()->whereKey($row->access_token_id)->delete();
        $row->update(['signed_out_at' => now(), 'push_token' => null]);

        return $this->done('The device is signed out.');
    }

    public function signOutOtherDevices(): JsonResponse
    {
        $this->signOutOthers($this->me());

        return $this->done('All other devices are signed out.');
    }

    public function pause(Request $request, ShiftService $shifts): JsonResponse
    {
        $input = $request->validate(['until' => ['nullable', 'date', 'after:now'], 'reason' => ['nullable', 'string', 'max:50']]);
        $user = $this->me();
        $this->mustBeFree($user);
        DB::transaction(function () use ($user, $input, $shifts) {
            $user->forceFill(['status' => UserStatus::Paused, 'paused_until' => $input['until'] ?? null])->save();
            $user->accountRequests()->create(['type' => 'pause', 'status' => 'completed', 'reason' => $input['reason'] ?? null, 'completed_at' => now()]);
            if ($user->driver) {
                $shifts->goOffline($user->driver);
            }
        });

        return $this->show();
    }

    /** Asks to delete the account. It is deleted after 30 days, unless the person comes back. */
    public function delete(Request $request, ShiftService $shifts): JsonResponse
    {
        $input = $request->validate(['password' => ['nullable', 'string'], 'reason' => ['nullable', 'string', 'max:50'], 'note' => ['nullable', 'string', 'max:1000']]);
        $user = $this->me();
        $this->confirmPassword($user, $input['password'] ?? null);
        $this->mustBeFree($user);
        if ((float) ($user->driver?->wallet?->balance ?? 0) != 0.0) {
            throw new ApiError('wallet_not_empty', 'Your wallet balance must be zero first.', 409);
        }
        DB::transaction(function () use ($user, $input, $shifts) {
            $user->forceFill(['status' => UserStatus::DeletionRequested])->save();
            $user->accountRequests()->where(['type' => 'delete', 'status' => 'pending'])->update(['status' => 'cancelled']);
            $user->accountRequests()->create(['type' => 'delete', 'reason' => $input['reason'] ?? null, 'note' => $input['note'] ?? null, 'due_at' => now()->addDays(30)]);
            if ($user->driver) {
                $shifts->goOffline($user->driver);
            }
        });

        return $this->show();
    }

    /** Ends a pause, or cancels a request to delete. */
    public function resume(): JsonResponse
    {
        $user = $this->me();
        $user->accountRequests()->where('status', 'pending')->update(['status' => 'cancelled']);
        $user->forceFill(['status' => UserStatus::Active, 'paused_until' => null])->save();

        return $this->show();
    }

    /** Everything we keep about the person. */
    public function export(): JsonResponse
    {
        $user = $this->me()->load(['settings', 'passengerProfile.accessibilityOptions:id,key', 'savedPlaces', 'trustedContacts', 'paymentMethods', 'driver.vehicles', 'supportTickets', 'sosAlerts', 'ratingsGiven', 'devices']);

        return $this->data([
            'account' => $user->toArray(),
            'trips' => Trip::where('passenger_id', $user->id)->orWhere('booked_by_id', $user->id)->when($user->driver, fn ($q) => $q->orWhere('driver_id', $user->driver->id))->get()->toArray(),
            'exported_at' => now(),
        ])->withHeaders(['Content-Disposition' => 'attachment; filename="maak-data.json"']);
    }

    /** @return array{string, string} */
    private function destination(Request $request): array
    {
        $user = $this->me();
        $channel = $request->validate(['channel' => ['required', 'in:phone,email']])['channel'];
        $value = $request->input('value') ?: $user->{$channel};
        $value = $channel === 'phone' ? Phone::normalize($value) : Str::lower((string) $value);
        validator(['value' => $value], ['value' => [
            'required', $channel === 'phone' ? 'regex:'.Phone::PATTERN : 'email', 'max:255', Rule::unique('users', $channel)->ignore($user->id),
        ]])->validate();

        return [$channel, $value];
    }

    private function confirmPassword(User $user, ?string $password): void
    {
        if ($user->password && ! Hash::check((string) $password, $user->password)) {
            throw new ApiError('wrong_password', 'The password is wrong.');
        }
    }

    private function signOutOthers(User $user): void
    {
        $current = $user->currentAccessToken()->id;
        $user->tokens()->whereKeyNot($current)->delete();
        $user->devices()->whereNull('signed_out_at')->where('access_token_id', '!=', $current)->update(['signed_out_at' => now(), 'push_token' => null]);
    }

    private function mustBeFree(User $user): void
    {
        if ($user->trips()->active()->exists() || $user->driver?->trips()->active()->exists()) {
            throw new ApiError('on_trip', 'Finish your current trip first.', 409);
        }
    }
}
