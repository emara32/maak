<?php

namespace App\Enums;

/** Values of users.status. */
enum UserStatus: string
{
    case Active = 'active';
    case Paused = 'paused';
    case Suspended = 'suspended';
    case DeletionRequested = 'deletion_requested';
}
