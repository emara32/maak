<?php

namespace App\Services;

use App\Contracts\SmsSender;
use Illuminate\Support\Facades\Log;

/** Writes messages to storage/logs instead of sending them. Replace it before launch. */
class LogSmsSender implements SmsSender
{
    public function send(string $phone, string $text): void
    {
        if (app()->isProduction()) {
            Log::error('No SMS company is connected. A message was not sent.');

            return;
        }
        Log::info("SMS to {$phone}: {$text}");
    }
}
