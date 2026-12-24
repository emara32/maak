<?php

namespace App\Enums;

/** Values of verification_codes.purpose. */
enum CodePurpose: string
{
    case SignUp = 'sign_up';
    case ChangePhone = 'change_phone';
    case ChangeEmail = 'change_email';
    case ResetPassword = 'reset_password';
    case TwoFactor = 'two_factor';
}
