<?php

namespace App\Services;

use App\Contracts\PushSender;
use App\Enums\NotificationTopic;
use App\Models\User;
use App\Notifications\AppNotification;

/** Adds a notification to the list in the app, and sends a push if the person did not turn the topic off. */
class Notifier
{
    public function __construct(private PushSender $push) {}

    /** $category is the tab on the notifications screen: rides, payments, account or updates. */
    public function send(?User $user, NotificationTopic $topic, string $category, string $title, string $body, array $values = [], array $data = []): void
    {
        if (! $user) {
            return;
        }

        $user->notify(new AppNotification([
            'category' => $category,
            'title' => ['en' => __($title, $values, 'en'), 'ar' => __($title, $values, 'ar')],
            'body' => ['en' => __($body, $values, 'en'), 'ar' => __($body, $values, 'ar')],
        ] + $data));

        if ($user->notificationPreferences()->where(['topic' => $topic, 'enabled' => false])->exists()) {
            return;
        }
        $locale = $user->settings?->locale ?? 'ar';
        $this->push->send($user, __($title, $values, $locale), __($body, $values, $locale), ['category' => $category] + $data);
    }
}
