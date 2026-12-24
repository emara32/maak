<?php

namespace App\Enums;

/** Values of users.staff_role. */
enum StaffRole: string
{
    case Admin = 'admin';
    case Support = 'support';
    case Safety = 'safety';
    case Reviewer = 'reviewer';
    case Finance = 'finance';
}
