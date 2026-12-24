<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class AppVersion extends Model
{
    protected $fillable = [
        'app',
        'platform',
        'latest_version',
        'minimum_version',
        'store_url',
    ];
}
