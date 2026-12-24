<?php

namespace App\Enums;

/** Values of trips.payment_type and payments.type. */
enum PaymentType: string
{
    case Cash = 'cash';
    case Card = 'card';
    case Wallet = 'wallet';
}
