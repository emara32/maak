<?php

namespace App\Enums;

/** Values of drivers.status. */
enum DriverStatus: string
{
    case Draft = 'draft';
    case Pending = 'pending';
    case Approved = 'approved';
    case Rejected = 'rejected';
    case OnHold = 'on_hold';
}
