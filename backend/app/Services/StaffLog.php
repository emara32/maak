<?php

namespace App\Services;

use App\Models\StaffAction;
use Illuminate\Database\Eloquent\Model;

/** Keeps who did what in the staff area. */
class StaffLog
{
    public function write(string $action, ?Model $subject = null, array $details = []): void
    {
        StaffAction::create([
            'staff_id' => request()->user()->id, 'action' => $action, 'subject_type' => $subject?->getMorphClass(), 'subject_id' => $subject?->getKey(),
            'details' => $details ?: null, 'ip_address' => request()->ip(),
        ]);
    }
}
