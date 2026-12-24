<?php

namespace App\Services;

use App\Contracts\PushSender;
use App\Models\User;
use Illuminate\Support\Facades\Log;

/** Writes push notifications to the log. Replace it with Firebase Cloud Messaging before launch. */
class LogPushSender implements PushSender
{
    public function send(User $user, string $title, string $body, array $data = []): void
    {
        Log::debug("Push to user {$user->id}: {$title}");
    }
}
