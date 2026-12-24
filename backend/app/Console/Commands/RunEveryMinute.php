<?php

namespace App\Console\Commands;

use App\Enums\NotificationTopic;
use App\Enums\TripStatus;
use App\Enums\UserStatus;
use App\Models\AppSetting;
use App\Models\Driver;
use App\Models\Trip;
use App\Models\User;
use App\Services\Dispatcher;
use App\Services\Notifier;
use App\Services\ShiftService;
use Illuminate\Console\Command;
use Throwable;

class RunEveryMinute extends Command
{
    protected $signature = 'maak:minute';

    protected $description = 'Searches for drivers, starts booked trips, sends reminders and closes forgotten shifts';

    public function handle(Dispatcher $dispatcher, Notifier $notifier, ShiftService $shifts): int
    {
        $lead = (int) AppSetting::valueOf('booked_trip_reminder_minutes', 30);
        $this->each(Trip::where('status', TripStatus::Scheduled)->where('scheduled_at', '<=', now()->addMinutes($lead)), fn (Trip $trip) => $this->startBooked($trip, $dispatcher, $notifier));
        $this->each(Trip::where('status', TripStatus::Searching), fn (Trip $trip) => $dispatcher->advance($trip));

        $this->each(Trip::where('status', TripStatus::Scheduled)->whereNotNull('driver_id')->where('driver_reminder_at', '<=', now()), function (Trip $trip) use ($notifier) {
            $trip->update(['driver_reminder_at' => null]);
            $notifier->send($trip->driver->user, NotificationTopic::BookedTrips, 'rides', 'Booked ride soon', 'Pickup at :place.', ['place' => $trip->pickup_name], ['trip_id' => $trip->id]);
        });

        // The app stopped sending its place, so the driver cannot get requests anyway.
        $this->each(Driver::where('is_online', true)->where('located_at', '<', now()->subMinutes(30))->whereDoesntHave('trips', fn ($q) => $q->active()), fn (Driver $driver) => $shifts->goOffline($driver));
        $this->each(Driver::where('is_online', true)->whereHas('settings', fn ($q) => $q->where('offline_when_hours_end', true))->whereDoesntHave('trips', fn ($q) => $q->active()), function (Driver $driver) use ($shifts) {
            $local = now()->timezone(config('maak.timezone'));
            $day = $driver->workingHours()->where('weekday', $local->dayOfWeek)->first();
            if ($day?->ends_at && substr($day->ends_at, 0, 5) === $local->format('H:i')) {
                $shifts->goOffline($driver);
            }
        });

        User::where('status', UserStatus::Paused)->where('paused_until', '<=', now())->update(['status' => UserStatus::Active, 'paused_until' => null]);

        return self::SUCCESS;
    }

    private function startBooked(Trip $trip, Dispatcher $dispatcher, Notifier $notifier): void
    {
        if ($trip->driver) {
            $busy = $trip->driver->trips()->active()->exists();
            $able = Driver::whereKey($trip->driver_id)->where('status', 'approved')->suitableFor($trip)->exists();
            if ($able && ! $busy) {
                $trip->eta_at = $trip->scheduled_at;
                $trip->moveTo(TripStatus::Accepted);
                $notifier->send($trip->driver->user, NotificationTopic::BookedTrips, 'rides', 'Time for your booked ride', 'Go to :place now.', ['place' => $trip->pickup_name], ['trip_id' => $trip->id]);

                return;
            }
            if ($able && $trip->scheduled_at->gt(now()->addMinutes(10))) {
                return; // The driver may finish the current trip in time.
            }
            $trip->driver_id = null;
            $trip->vehicle_id = null;
        }
        $trip->moveTo(TripStatus::Searching);
        $dispatcher->start($trip);
    }

    /** One bad row must not stop the others. */
    private function each($query, callable $do): void
    {
        foreach ($query->get() as $row) {
            try {
                $do($row);
            } catch (Throwable $e) {
                report($e);
            }
        }
    }
}
