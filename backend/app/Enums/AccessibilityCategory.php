<?php

namespace App\Enums;

/** Values of accessibility_options.category. */
enum AccessibilityCategory: string
{
    case Need = 'need';
    case Assistance = 'assistance';
    case Boarding = 'boarding';
    case Communication = 'communication';
}
