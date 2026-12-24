<?php

namespace App\Enums;

/** Values of notification_preferences.topic. */
enum NotificationTopic: string
{
    case RideRequests = 'ride_requests';
    case BookedTrips = 'booked_trips';
    case Messages = 'messages';
    case Earnings = 'earnings';
    case Payments = 'payments';
    case Verification = 'verification';
    case Offers = 'offers';
    case AccessibilityUpdates = 'accessibility_updates';
}
