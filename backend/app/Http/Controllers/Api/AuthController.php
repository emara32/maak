<?php

namespace App\Http\Controllers\Api;

use App\Enums\CodePurpose;
use App\Enums\TwoFactorMethod;
use App\Enums\UserStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\Device;
use App\Models\SocialAccount;
use App\Models\User;
use App\Services\CodeService;
use App\Services\GoogleTokens;
use App\Support\Phone;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\Rules\Password;

class AuthController extends Controller
{
    public function __construct(private CodeService $codes) {}

    public function register(Request $request): JsonResponse
    {
        $request->merge(['phone' => Phone::normalize($request->input('phone')), 'email' => Str::lower((string) $request->input('email')) ?: null]);
        $input = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'phone' => ['required', 'regex:'.Phone::PATTERN, 'unique:users,phone'],
            'email' => ['nullable', 'email', 'max:255', 'unique:users,email'],
            'password' => ['required', 'confirmed', Password::min(8)],
            'role' => ['required', 'in:passenger,driver'],
            ...$this->deviceRules(),
        ]);

        $user = DB::transaction(function () use ($input) {
            $user = User::create(['name' => $input['name'], 'phone' => $input['phone'], 'email' => $input['email'] ?? null, 'password' => $input['password']]);
            $this->prepare($user, $input['role']);

            return $user;
        });
        $this->codes->send($user, CodePurpose::SignUp, $user->phone);

        return $this->signIn($user, $input['device'], 201);
    }

    public function login(Request $request): JsonResponse
    {
        $input = $request->validate([
            'login' => ['required', 'string', 'max:255'],
            'password' => ['required', 'string'],
            ...$this->deviceRules(),
        ]);
        $user = $this->find($input['login']);
        if (! $user || ! $user->password || ! Hash::check($input['password'], $user->password)) {
            throw new ApiError('wrong_login', 'The phone, email or password is wrong.', 401);
        }

        return $this->firstStep($user, $input['device']);
    }

    public function google(Request $request, GoogleTokens $google): JsonResponse
    {
        $input = $request->validate([
            'id_token' => ['required', 'string'],
            'role' => ['required', 'in:passenger,driver'],
            ...$this->deviceRules(),
        ]);
        $person = $google->verify($input['id_token']);

        $user = DB::transaction(function () use ($person, $input) {
            $linked = SocialAccount::where(['provider' => 'google', 'provider_user_id' => $person['id']])->first();
            if ($linked) {
                return $linked->user ?? throw new ApiError('account_deleted', 'This account was deleted.', 403);
            }
            if (! $person['email'] || ! $person['email_verified']) {
                throw new ApiError('google_failed', 'Google could not confirm this sign-in. Try again.', 401);
            }

            $user = User::firstWhere('email', $person['email']);
            if ($user && ! $user->email_verified_at) {
                // Someone typed this email without proving it is theirs, so the accounts are not joined.
                throw new ApiError('email_not_verified', 'Sign in with your password and confirm your email first.', 409);
            }
            if (! $user) {
                $user = User::create(['name' => $person['name'] ?? Str::before($person['email'], '@'), 'email' => $person['email']]);
                $user->forceFill(['email_verified_at' => now()])->save();
                $this->prepare($user, $input['role']);
            }
            $user->socialAccounts()->create(['provider' => 'google', 'provider_user_id' => $person['id'], 'email' => $person['email']]);

            return $user;
        });

        return $this->firstStep($user, $input['device']);
    }

    /** The second step, when it is on. A backup code works too. */
    public function twoFactor(Request $request): JsonResponse
    {
        $input = $request->validate(['challenge' => ['required', 'string'], 'code' => ['required', 'string', 'max:20'], ...$this->deviceRules()]);
        $user = User::find(Cache::get('two-factor:'.$input['challenge'], 0));
        if (! $user) {
            throw new ApiError('challenge_expired', 'Sign in again.', 401);
        }

        $backup = collect($user->two_factor_backup_codes ?? []);
        $hash = hash('sha256', Str::lower($input['code']));
        if ($backup->contains($hash)) {
            $user->forceFill(['two_factor_backup_codes' => $backup->reject(fn ($code) => $code === $hash)->values()->all()])->save();
        } else {
            $this->codes->check($user, CodePurpose::TwoFactor, $this->twoFactorDestination($user), $input['code']);
        }
        Cache::forget('two-factor:'.$input['challenge']);

        return $this->signIn($user, $input['device']);
    }

    public function forgotPassword(Request $request): JsonResponse
    {
        $input = $request->validate(['login' => ['required', 'string', 'max:255']]);
        $user = $this->find($input['login']);
        if ($user) {
            $this->codes->send($user, CodePurpose::ResetPassword, str_contains($input['login'], '@') ? $user->email : $user->phone);
        }

        // The same answer either way, so nobody can find out who has an account.
        return $this->done('If this account exists, we sent a code.');
    }

    public function resetPassword(Request $request): JsonResponse
    {
        $input = $request->validate([
            'login' => ['required', 'string', 'max:255'],
            'code' => ['required', 'digits:6'],
            'password' => ['required', 'confirmed', Password::min(8)],
        ]);
        $user = $this->find($input['login']) ?? throw new ApiError('wrong_code', 'The code is wrong or has expired.');
        $byEmail = str_contains($input['login'], '@');
        $this->codes->check($user, CodePurpose::ResetPassword, $byEmail ? $user->email : $user->phone, $input['code']);

        $user->forceFill([
            'password' => $input['password'], 'password_changed_at' => now(),
            $byEmail ? 'email_verified_at' : 'phone_verified_at' => now(),
        ])->save();
        $user->tokens()->delete();
        $user->devices()->whereNull('signed_out_at')->update(['signed_out_at' => now(), 'push_token' => null]);

        return $this->done('Your password was changed. Sign in again.');
    }

    public function logout(): JsonResponse
    {
        $token = $this->me()->currentAccessToken();
        Device::where('access_token_id', $token->id)->update(['signed_out_at' => now(), 'push_token' => null]);
        $token->delete();

        return $this->done('You are signed out.');
    }

    private function find(string $login): ?User
    {
        return str_contains($login, '@')
            ? User::firstWhere('email', Str::lower($login))
            : User::firstWhere('phone', Phone::normalize($login));
    }

    private function prepare(User $user, string $role): void
    {
        $user->settings()->create(['locale' => app()->getLocale()]);
        if ($role === 'passenger') {
            $user->passengerProfile()->create();
        }
    }

    private function firstStep(User $user, array $device): JsonResponse
    {
        if ($user->status === UserStatus::Suspended) {
            throw new ApiError('suspended', 'Your account is suspended. Contact support.', 403);
        }
        if (! $user->two_factor_method) {
            return $this->signIn($user, $device);
        }

        $this->codes->send($user, CodePurpose::TwoFactor, $this->twoFactorDestination($user));
        $challenge = Str::random(48);
        Cache::put('two-factor:'.$challenge, $user->id, now()->addMinutes(10));

        return $this->data(['two_factor_required' => true, 'method' => $user->two_factor_method, 'challenge' => $challenge]);
    }

    private function twoFactorDestination(User $user): string
    {
        return $user->two_factor_method === TwoFactorMethod::Email ? $user->email : $user->phone;
    }

    private function signIn(User $user, array $device, int $status = 200): JsonResponse
    {
        $token = $user->createToken($device['name'] ?? $device['platform']);
        if (! empty($device['push_token'])) {
            Device::where('push_token', $device['push_token'])->update(['push_token' => null]);
        }
        $user->devices()->create($device + ['access_token_id' => $token->accessToken->id, 'last_active_at' => now()]);

        return $this->data(['token' => $token->plainTextToken, 'user' => UserResource::make($user->fresh())], $status);
    }

    private function deviceRules(): array
    {
        return [
            'device' => ['required', 'array:app,platform,name,app_version,push_token'],
            'device.app' => ['required', 'in:passenger,driver,staff'],
            'device.platform' => ['required', 'in:android,ios,web'],
            'device.name' => ['nullable', 'string', 'max:100'],
            'device.app_version' => ['nullable', 'string', 'max:20'],
            'device.push_token' => ['nullable', 'string', 'max:255'],
        ];
    }
}
