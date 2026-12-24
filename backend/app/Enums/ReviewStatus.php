<?php

namespace App\Enums;

/** Values of documents, vehicles, vehicle photos, vehicle features and payout accounts. */
enum ReviewStatus: string
{
    case Pending = 'pending';
    case Approved = 'approved';
    case Rejected = 'rejected';
    case Expired = 'expired';
}
