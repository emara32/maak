<?php

use Illuminate\Support\Facades\Schedule;

// Needs one cron line on the server: * * * * * php /path/artisan schedule:run
Schedule::command('maak:minute')->everyMinute()->withoutOverlapping(5);
Schedule::command('maak:daily')->dailyAt('03:15')->timezone('Africa/Cairo')->withoutOverlapping();
Schedule::command('sanctum:prune-expired --hours=24')->daily();
