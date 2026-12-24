<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class UserSetting extends Model
{
    protected $fillable = [
        'user_id',
        'locale',
        'theme',
        'text_size',
        'high_contrast',
        'reduce_animations',
        'screen_reader_support',
        'voice_guidance',
        'spoken_notifications',
        'visual_notifications',
        'voice_speed',
        'larger_touch_targets',
        'extended_interaction_time',
        'simplified_navigation',
        'communication_mode',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'locale' => 'ar',
        'theme' => 'system',
        'text_size' => 'default',
        'high_contrast' => false,
        'reduce_animations' => false,
        'screen_reader_support' => false,
        'voice_guidance' => false,
        'spoken_notifications' => false,
        'visual_notifications' => false,
        'voice_speed' => 'normal',
        'larger_touch_targets' => false,
        'extended_interaction_time' => false,
        'simplified_navigation' => false,
    ];

    protected function casts(): array
    {
        return [
            'high_contrast' => 'boolean',
            'reduce_animations' => 'boolean',
            'screen_reader_support' => 'boolean',
            'voice_guidance' => 'boolean',
            'spoken_notifications' => 'boolean',
            'visual_notifications' => 'boolean',
            'larger_touch_targets' => 'boolean',
            'extended_interaction_time' => 'boolean',
            'simplified_navigation' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
