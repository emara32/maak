<?php

namespace App\Services;

use App\Contracts\SmsSender;
use App\Enums\CodePurpose;
use App\Exceptions\ApiError;
use App\Models\User;
use App\Models\VerificationCode;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\RateLimiter;

/** Sends and checks the 6-digit codes. */
class CodeService
{
    private const MINUTES = 10;

    private const ATTEMPTS = 5;

    public function __construct(private SmsSender $sms) {}

    public function send(?User $user, CodePurpose $purpose, string $destination): void
    {
        $key = 'code:'.$destination;
        if (RateLimiter::tooManyAttempts($key.':minute', 1) || RateLimiter::tooManyAttempts($key.':hour', 6)) {
            throw new ApiError('too_many_codes', 'Wait a moment before you ask for a new code.', 429);
        }
        RateLimiter::hit($key.':minute', 60);
        RateLimiter::hit($key.':hour', 3600);

        $code = (string) random_int(100000, 999999);
        $isEmail = str_contains($destination, '@');

        VerificationCode::where(['destination' => $destination, 'purpose' => $purpose])->whereNull('used_at')->delete();
        VerificationCode::create([
            'user_id' => $user?->id,
            'purpose' => $purpose,
            'channel' => $isEmail ? 'email' : 'sms',
            'destination' => $destination,
            'code_hash' => Hash::make($code),
            'expires_at' => now()->addMinutes(self::MINUTES),
        ]);

        $text = __('Your MA\'AK code is :code. Do not share it with anyone.', ['code' => $code]);
        $isEmail
            ? Mail::raw($text, fn ($mail) => $mail->to($destination)->subject(__('Your MA\'AK code')))
            : $this->sms->send($destination, $text);
    }

    /** Checks the code and uses it up. */
    public function check(?User $user, CodePurpose $purpose, string $destination, string $code): void
    {
        $accepted = DB::transaction(function () use ($user, $purpose, $destination, $code) {
            $row = VerificationCode::where(['destination' => $destination, 'purpose' => $purpose])
                ->when($user, fn ($query) => $query->where('user_id', $user->id))
                ->whereNull('used_at')->where('expires_at', '>', now())
                ->latest('id')->lockForUpdate()->first();
            if (! $row || $row->attempts >= self::ATTEMPTS) {
                return false;
            }
            if (! Hash::check($code, $row->code_hash)) {
                $row->increment('attempts');

                return false;
            }
            $row->update(['used_at' => now()]);

            return true;
        });

        if (! $accepted) {
            throw new ApiError('wrong_code', 'The code is wrong or has expired.');
        }
    }
}
