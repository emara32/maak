<?php

namespace App\Enums;

/** Values of payouts.status. */
enum PayoutStatus: string
{
    case Requested = 'requested';
    case Processing = 'processing';
    case Received = 'received';
    case Failed = 'failed';
}
