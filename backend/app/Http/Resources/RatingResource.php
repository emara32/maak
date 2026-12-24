<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin \App\Models\Rating */
class RatingResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $ar = app()->getLocale() === 'ar';

        return [
            'id' => $this->id,
            'trip_id' => $this->trip_id,
            'stars' => $this->stars,
            'comment' => $this->comment,
            'tags' => $this->tags->map(fn ($tag) => ['key' => $tag->key, 'name' => $ar ? $tag->name_ar : $tag->name_en]),
            'from' => strtok($this->rater->name, ' '),
            'reply' => $this->reply,
            'replied_at' => $this->replied_at,
            'created_at' => $this->created_at,
        ];
    }
}
