<?php

namespace App\Enums;

/** Values of trips.status. */
enum TripStatus: string
{
    case Scheduled = 'scheduled';
    case Searching = 'searching';
    case Accepted = 'accepted';
    case Arrived = 'arrived';
    case Boarding = 'boarding';
    case InProgress = 'in_progress';
    case Completed = 'completed';
    case Cancelled = 'cancelled';
    case NoDriver = 'no_driver';

    /** The trip still needs a driver or is on its way. */
    public static function active(): array
    {
        return [self::Accepted, self::Arrived, self::Boarding, self::InProgress];
    }

    /** The statuses this one can move to. */
    public function next(): array
    {
        return match ($this) {
            self::Scheduled => [self::Searching, self::Accepted, self::Cancelled],
            self::Searching => [self::Accepted, self::NoDriver, self::Cancelled],
            self::Accepted => [self::Arrived, self::Searching, self::Cancelled],
            self::Arrived => [self::Boarding, self::Searching, self::Cancelled],
            self::Boarding => [self::InProgress, self::Cancelled],
            self::InProgress => [self::Completed],
            self::Completed, self::Cancelled, self::NoDriver => [],
        };
    }

    public function canMoveTo(self $status): bool
    {
        return in_array($status, $this->next(), true);
    }
}
