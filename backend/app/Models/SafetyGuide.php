<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class SafetyGuide extends Model
{
    protected $fillable = [
        'stage',
        'title_en',
        'title_ar',
        'text_en',
        'text_ar',
        'sort_order',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'sort_order' => 0,
    ];

    protected function casts(): array
    {
        return [
            'sort_order' => 'integer',
        ];
    }
}
