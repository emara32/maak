<?php

namespace App\Enums;

/** Values of support_tickets.kind. */
enum TicketKind: string
{
    case Question = 'question';
    case TripIssue = 'trip_issue';
    case Problem = 'problem';
    case Incident = 'incident';
    case Accident = 'accident';
    case PassengerConcern = 'passenger_concern';
    case PassengerReport = 'passenger_report';
    case ReviewReport = 'review_report';
}
