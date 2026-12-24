<?php

namespace App\Enums;

/** Values of users.two_factor_method. */
enum TwoFactorMethod: string
{
    case Sms = 'sms';
    case App = 'app';
    case Email = 'email';
}
