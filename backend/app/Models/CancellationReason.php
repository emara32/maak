<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class CancellationReason extends Model
{
    protected $fillable = [
        'audience',
        'key',
        'name_en',
        'name_ar',
        'takes_driver_offline',
        'sort_order',
        'is_active',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'takes_driver_offline' => false,
        'sort_order' => 0,
        'is_active' => true,
    ];

    protected function casts(): array
    {
        return [
            'takes_driver_offline' => 'boolean',
            'sort_order' => 'integer',
            'is_active' => 'boolean',
        ];
    }
}
