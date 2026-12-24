<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Device extends Model
{
    protected $fillable = [
        'user_id',
        'access_token_id',
        'app',
        'platform',
        'name',
        'app_version',
        'push_token',
        'city',
        'last_active_at',
        'signed_out_at',
    ];

    protected function casts(): array
    {
        return [
            'last_active_at' => 'datetime',
            'signed_out_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
