<?php

namespace App\Models;

use App\Enums\TripCheckStep;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TripCheck extends Model
{
    public $timestamps = false;

    protected $fillable = [
        'trip_id',
        'step',
        'checked_at',
    ];

    protected function casts(): array
    {
        return [
            'step' => TripCheckStep::class,
            'checked_at' => 'datetime',
        ];
    }

    public function trip(): BelongsTo
    {
        return $this->belongsTo(Trip::class);
    }
}
