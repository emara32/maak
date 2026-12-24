<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DriverWorkingHour extends Model
{
    protected $fillable = [
        'driver_id',
        'weekday',
        'is_working',
        'starts_at',
        'ends_at',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'is_working' => true,
    ];

    protected function casts(): array
    {
        return [
            'weekday' => 'integer',
            'is_working' => 'boolean',
        ];
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(Driver::class);
    }
}
