<?php

namespace App\Notifications;

use Illuminate\Notifications\Notification;

class AppNotification extends Notification
{
    public function __construct(private array $content) {}

    public function via(): array
    {
        return ['database'];
    }

    public function toArray(): array
    {
        return $this->content;
    }
}
