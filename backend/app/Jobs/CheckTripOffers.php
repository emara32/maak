<?php

namespace App\Jobs;

use App\Models\Trip;
use App\Services\Dispatcher;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class CheckTripOffers implements ShouldQueue
{
    use Queueable;

    public function __construct(public int $tripId) {}

    public function handle(Dispatcher $dispatcher): void
    {
        if ($trip = Trip::find($this->tripId)) {
            $dispatcher->start($trip);
        }
    }
}
