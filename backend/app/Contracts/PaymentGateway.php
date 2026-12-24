<?php

namespace App\Contracts;

use App\Models\Payment;
use App\Models\PaymentMethod;

interface PaymentGateway
{
    /** The short name saved with each payment. */
    public function name(): string;

    /**
     * Checks the token that the payment company gave to the app.
     *
     * @return array{brand: ?string, last_four: ?string, expiry_month: ?int, expiry_year: ?int, token: string}
     */
    public function verifyToken(string $type, string $token): array;

    /** Takes the money. Returns the reference of the payment company, or throws PaymentFailed. */
    public function charge(PaymentMethod $method, Payment $payment): string;

    /** Sends money back. Returns the reference, or throws PaymentFailed. */
    public function refund(Payment $payment, string $amount): string;
}
