<?php

namespace App\Contracts;

use App\Models\User;

interface PushSender
{
    public function send(User $user, string $title, string $body, array $data = []): void;
}
