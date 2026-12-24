<?php

namespace App\Services;

use App\Contracts\PaymentGateway;
use App\Exceptions\ApiError;
use App\Exceptions\PaymentFailed;
use App\Models\Payment;
use App\Models\PaymentMethod;
use Illuminate\Support\Str;

/**
 * Pretends to be a payment company while MAAK_FAKE_PAYMENTS is on. No money moves.
 * The token "tok_declined" can be saved but every charge on it fails.
 */
class TestPaymentGateway implements PaymentGateway
{
    public function name(): string
    {
        return 'test';
    }

    public function verifyToken(string $type, string $token): array
    {
        $this->mustBeOn();

        return [
            'brand' => $type === 'card' ? 'visa' : 'vodafone_cash',
            'last_four' => '4242',
            'expiry_month' => $type === 'card' ? 12 : null,
            'expiry_year' => $type === 'card' ? 2030 : null,
            'token' => $token,
        ];
    }

    public function charge(PaymentMethod $method, Payment $payment): string
    {
        if (! config('maak.fake_payments') || app()->isProduction()) {
            throw new PaymentFailed('No payment company is connected.');
        }
        if ($method->gateway_token === 'tok_declined') {
            throw new PaymentFailed('The card was declined.');
        }

        return 'test_'.Str::lower(Str::random(16));
    }

    public function refund(Payment $payment, string $amount): string
    {
        if (! config('maak.fake_payments') || app()->isProduction()) {
            throw new PaymentFailed('No payment company is connected.');
        }

        return 'refund_'.Str::lower(Str::random(16));
    }

    private function mustBeOn(): void
    {
        if (! config('maak.fake_payments') || app()->isProduction()) {
            throw new ApiError('payments_unavailable', 'Card and wallet payments are not available yet.', 503);
        }
    }
}
