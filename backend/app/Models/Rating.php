<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

class Rating extends Model
{
    protected $fillable = [
        'trip_id',
        'rater_id',
        'rated_id',
        'about',
        'stars',
        'comment',
        'reply',
        'replied_at',
        'is_hidden',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'is_hidden' => false,
    ];

    protected function casts(): array
    {
        return [
            'stars' => 'integer',
            'replied_at' => 'datetime',
            'is_hidden' => 'boolean',
        ];
    }

    public function trip(): BelongsTo
    {
        return $this->belongsTo(Trip::class);
    }

    public function rater(): BelongsTo
    {
        return $this->belongsTo(User::class, 'rater_id')->withTrashed();
    }

    public function rated(): BelongsTo
    {
        return $this->belongsTo(User::class, 'rated_id')->withTrashed();
    }

    public function tags(): BelongsToMany
    {
        return $this->belongsToMany(RatingTag::class, 'rating_rating_tag');
    }
}
