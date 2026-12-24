<?php

namespace App\Http\Controllers\Api;

use App\Enums\NotificationTopic;
use App\Enums\TicketStatus;
use App\Enums\TripStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\MessageResource;
use App\Models\Conversation;
use App\Models\Message;
use App\Models\SupportTicket;
use App\Models\Trip;
use App\Services\Notifier;
use App\Support\Uploads;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/** The chat of a trip, and the chat of a support ticket. */
class MessageController extends Controller
{
    public function __construct(private Notifier $notifier) {}

    public function tripIndex(Request $request, Trip $trip): JsonResponse
    {
        $this->tripMember($trip);

        return $this->messages($request, $trip->conversation);
    }

    public function tripStore(Request $request, Trip $trip): JsonResponse
    {
        $this->tripMember($trip);
        $closed = ! $trip->driver_id || ! (in_array($trip->status, TripStatus::active(), true)
            || ($trip->status === TripStatus::Scheduled) || $trip->completed_at?->gt(now()->subDay()));
        if ($closed) {
            throw new ApiError('chat_closed', 'This chat is closed.', 409);
        }

        $me = $this->me();
        $message = $this->add($request, $trip->conversation()->firstOrCreate());
        $other = $trip->driver->user_id === $me->id ? $trip->passenger : $trip->driver->user;
        $this->notifier->send($other, NotificationTopic::Messages, 'rides', 'New message', ':name sent you a message.', ['name' => strtok($me->name, ' ')], ['trip_id' => $trip->id]);

        return $this->data(MessageResource::make($message), 201);
    }

    public function ticketIndex(Request $request, SupportTicket $ticket): JsonResponse
    {
        $this->ticketMember($ticket);

        return $this->messages($request, $ticket->conversation);
    }

    public function ticketStore(Request $request, SupportTicket $ticket): JsonResponse
    {
        $this->ticketMember($ticket);
        if ($ticket->status === TicketStatus::Closed) {
            throw new ApiError('chat_closed', 'This chat is closed.', 409);
        }
        $me = $this->me();
        $message = $this->add($request, $ticket->conversation()->firstOrCreate());
        if ($ticket->user_id !== $me->id) {
            $ticket->forceFill(['status' => TicketStatus::Answered, 'answered_at' => $ticket->answered_at ?? now()])->save();
            $this->notifier->send($ticket->user, NotificationTopic::Messages, 'account', 'Support answered you', 'Open :number to read the answer.', ['number' => $ticket->number], ['ticket_id' => $ticket->id]);
        } elseif ($ticket->status === TicketStatus::Answered) {
            $ticket->forceFill(['status' => TicketStatus::InReview])->save();
        }

        return $this->data(MessageResource::make($message), 201);
    }

    /** ?after=ID gives only newer messages. */
    private function messages(Request $request, ?Conversation $conversation): JsonResponse
    {
        $after = (int) ($request->validate(['after' => ['nullable', 'integer']])['after'] ?? 0);
        if (! $conversation) {
            return $this->data([]);
        }
        $conversation->messages()->whereNull('read_at')->where('sender_id', '!=', $this->me()->id)->update(['read_at' => now()]);

        return $this->data(MessageResource::collection($conversation->messages()->where('id', '>', $after)
            ->with(['sender', 'attachments'])->latest('id')->limit(100)->get()->reverse()->values()));
    }

    private function add(Request $request, Conversation $conversation): Message
    {
        $input = $request->validate(['body' => ['required_without:file', 'nullable', 'string', 'max:2000'], 'file' => ['nullable', ...Uploads::RULES]]);
        $file = $request->file('file');

        return DB::transaction(function () use ($input, $file, $conversation) {
            $message = $conversation->messages()->create([
                'sender_id' => $this->me()->id, 'body' => $input['body'] ?? null,
                'type' => $file ? (str_starts_with((string) $file->getMimeType(), 'audio/') ? 'voice' : 'file') : 'text',
            ]);
            if ($file) {
                Uploads::attach($message, $file, $this->me());
            }
            $conversation->update(['last_message_at' => now()]);

            return $message->load(['sender', 'attachments']);
        });
    }

    private function tripMember(Trip $trip): void
    {
        abort_unless($trip->hasPassengerSide($this->me()) || $trip->driver?->user_id === $this->me()->id, 404);
    }

    private function ticketMember(SupportTicket $ticket): void
    {
        abort_unless($ticket->user_id === $this->me()->id || $this->me()->isStaff(), 404);
    }
}
