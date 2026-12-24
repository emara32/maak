<?php

namespace App\Enums;

/** Values of trip_checks.step. */
enum TripCheckStep: string
{
    case RampDown = 'ramp_down';
    case HelpOffered = 'help_offered';
    case WheelchairSecured = 'wheelchair_secured';
    case SeatBelt = 'seat_belt';
    case RampStored = 'ramp_stored';
    case HelpedOut = 'helped_out';
    case NothingLeft = 'nothing_left';
}
