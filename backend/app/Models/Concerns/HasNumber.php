<?php

namespace App\Models\Concerns;

use Illuminate\Support\Str;

/** Gives a new row its public number, such as MAK-2026-001245, from its id. */
trait HasNumber
{
    abstract protected function makeNumber(): string;

    protected static function bootHasNumber(): void
    {
        static::creating(fn ($model) => $model->number ??= Str::random(20));
        static::created(function ($model) {
            if (! str_contains($model->number, '-')) {
                $model->number = $model->makeNumber();
                $model->saveQuietly();
            }
        });
    }
}
