<?php

namespace App\Models;

use App\Enums\NotificationTopic;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class NotificationPreference extends Model
{
    protected $fillable = [
        'user_id',
        'topic',
        'enabled',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'enabled' => true,
    ];

    protected function casts(): array
    {
        return [
            'topic' => NotificationTopic::class,
            'enabled' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
