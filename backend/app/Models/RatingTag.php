<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class RatingTag extends Model
{
    protected $fillable = [
        'about',
        'key',
        'name_en',
        'name_ar',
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

    public function ratings(): BelongsToMany
    {
        return $this->belongsToMany(Rating::class, 'rating_rating_tag');
    }
}
