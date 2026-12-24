<?php

namespace App\Enums;

/** Values of support_tickets.status. */
enum TicketStatus: string
{
    case Received = 'received';
    case InReview = 'in_review';
    case Answered = 'answered';
    case Closed = 'closed';
}
