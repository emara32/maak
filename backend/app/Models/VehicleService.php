<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class VehicleService extends Model
{
    protected $fillable = [
        'vehicle_id',
        'kind',
        'note',
        'due_at_km',
        'due_on',
        'done_at_km',
        'done_on',
    ];

    protected function casts(): array
    {
        return [
            'due_at_km' => 'integer',
            'due_on' => 'date',
            'done_at_km' => 'integer',
            'done_on' => 'date',
        ];
    }

    public function vehicle(): BelongsTo
    {
        return $this->belongsTo(Vehicle::class);
    }
}
