<?php

namespace App\Support;

use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\UploadedFile;

/** Files of messages and tickets. They stay on the private disk. */
class Uploads
{
    public const RULES = ['file', 'max:10240', 'mimes:jpg,jpeg,png,webp,pdf,mp3,m4a,aac,ogg,wav,mp4,webm'];

    public const DOCUMENT = ['file', 'max:10240', 'mimes:jpg,jpeg,png,webp,pdf'];

    public static function attach(Model $to, UploadedFile $file, User $by): void
    {
        $to->attachments()->create([
            'uploaded_by' => $by->id,
            'path' => $file->store('attachments', 'local'),
            'original_name' => mb_substr($file->getClientOriginalName(), 0, 200),
            'mime_type' => (string) $file->getMimeType(),
            'size_bytes' => $file->getSize(),
        ]);
    }
}
