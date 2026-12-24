<?php

namespace App\Enums;

/** Values of wallet_transactions.type. */
enum WalletTransactionType: string
{
    case TripFare = 'trip_fare';
    case ServiceFee = 'service_fee';
    case Tip = 'tip';
    case WaitingFee = 'waiting_fee';
    case Payout = 'payout';
    case PayoutReturned = 'payout_returned';
    case Correction = 'correction';
}
