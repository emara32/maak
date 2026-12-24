<?php

namespace App\Enums;

/** Values of payments.status. */
enum PaymentStatus: string
{
    case Pending = 'pending';
    case Paid = 'paid';
    case Failed = 'failed';
    case PartlyRefunded = 'partly_refunded';
    case Refunded = 'refunded';
}
