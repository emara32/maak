<?php

namespace App\Http\Controllers\Api;

use App\Enums\StaffRole;
use App\Http\Controllers\Controller;
use App\Models\Attachment;
use App\Models\Document;
use App\Models\Message;
use App\Models\VehiclePhoto;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

/** Private files, only for the people who may see them. */
class FileController extends Controller
{
    public function document(Document $document, string $side): StreamedResponse
    {
        abort_unless($document->driver->user_id === $this->me()->id || in_array($this->me()->staff_role, [StaffRole::Admin, StaffRole::Reviewer], true), 404);

        return $this->send($side === 'back' ? $document->back_path : $document->front_path);
    }

    public function vehiclePhoto(VehiclePhoto $photo): StreamedResponse
    {
        abort_unless($photo->vehicle->driver->user_id === $this->me()->id || $this->me()->isStaff(), 404);

        return $this->send($photo->path);
    }

    public function attachment(Attachment $attachment): StreamedResponse
    {
        $me = $this->me();
        $owner = $attachment->attachable;
        $conversation = $owner instanceof Message ? $owner->conversation : null;
        $ticket = $conversation ? $conversation->supportTicket : $owner;
        $trip = $conversation?->trip;
        $allowed = $trip
            ? $trip->hasPassengerSide($me) || $trip->driver?->user_id === $me->id || in_array($me->staff_role, [StaffRole::Admin, StaffRole::Safety], true)
            : $ticket && ($ticket->user_id === $me->id || $me->isStaff());
        abort_unless($allowed, 404);

        return $this->send($attachment->path, $attachment->original_name);
    }

    private function send(?string $path, ?string $name = null): StreamedResponse
    {
        abort_unless($path && Storage::disk('local')->exists($path), 404);

        return Storage::disk('local')->download($path, $name, ['Cache-Control' => 'private, no-store', 'X-Content-Type-Options' => 'nosniff']);
    }
}
