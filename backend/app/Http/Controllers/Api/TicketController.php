<?php

namespace App\Http\Controllers\Api;

use App\Enums\TicketKind;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\TicketResource;
use App\Models\Rating;
use App\Models\SupportTicket;
use App\Models\TicketCategory;
use App\Models\Trip;
use App\Support\Uploads;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/** Questions, trip problems, incidents, accidents, concerns about a passenger, and reported reviews. */
class TicketController extends Controller
{
    public function index()
    {
        return TicketResource::collection($this->me()->supportTickets()->with(['category', 'attachments'])->latest('id')->paginate($this->perPage()));
    }

    public function show(SupportTicket $ticket): JsonResponse
    {
        abort_unless($ticket->user_id === $this->me()->id || $this->me()->isStaff(), 404);

        return $this->data(TicketResource::make($ticket));
    }

    public function store(Request $request): JsonResponse
    {
        $kind = TicketKind::from($request->validate(['kind' => ['required', Rule::enum(TicketKind::class)]])['kind']);
        $aboutPassenger = in_array($kind, [TicketKind::PassengerConcern, TicketKind::PassengerReport], true);
        $input = $request->validate([
            'category' => ['nullable', Rule::exists('ticket_categories', 'key')->where('kind', $kind->value)],
            'trip_id' => [Rule::requiredIf($aboutPassenger || $kind === TicketKind::TripIssue), 'nullable', 'integer'],
            'rating_id' => [Rule::requiredIf($kind === TicketKind::ReviewReport), 'nullable', 'integer'],
            'description' => ['nullable', 'required_without:category', 'string', 'max:5000'],
            'contact_method' => ['nullable', 'in:phone,email,app'],
            'occurred_at' => ['nullable', 'date', 'before_or_equal:now'],
            'location' => ['nullable', 'string', 'max:255'],
            'has_injury' => ['nullable', 'boolean'],
            'details' => ['nullable', 'array', 'max:20'],
            'details.*' => ['nullable', 'max:500'],
            'files' => ['nullable', 'array', 'max:5'],
            'files.*' => Uploads::RULES,
        ]);

        $me = $this->me();
        $trip = null;
        if (isset($input['trip_id'])) {
            $trip = Trip::findOrFail($input['trip_id']);
            abort_unless($trip->hasPassengerSide($me) || $trip->driver?->user_id === $me->id, 404);
        }
        if ($aboutPassenger && $trip->driver?->user_id !== $me->id) {
            throw new ApiError('not_allowed', 'You are not allowed to do this.', 403);
        }
        $rating = isset($input['rating_id']) ? Rating::where('rated_id', $me->id)->findOrFail($input['rating_id']) : null;
        $about = match (true) {
            $rating !== null => $rating->rater_id,
            $aboutPassenger => $trip->passenger_id,
            $kind === TicketKind::TripIssue && $trip->hasPassengerSide($me) => $trip->driver?->user_id,
            default => null,
        };

        $ticket = DB::transaction(function () use ($request, $input, $kind, $me, $trip, $rating, $about) {
            $ticket = $me->supportTickets()->create([
                'kind' => $kind, 'ticket_category_id' => isset($input['category']) ? TicketCategory::firstWhere(['kind' => $kind, 'key' => $input['category']])->id : null,
                'trip_id' => $trip?->id ?? $rating?->trip_id, 'rating_id' => $rating?->id, 'about_user_id' => $about,
                'description' => $input['description'] ?? null, 'contact_method' => $input['contact_method'] ?? 'app',
                'occurred_at' => $input['occurred_at'] ?? null, 'location' => $input['location'] ?? null,
                'has_injury' => $input['has_injury'] ?? null, 'details' => $input['details'] ?? null,
                'is_urgent' => ($input['has_injury'] ?? false) || in_array($kind, [TicketKind::Accident, TicketKind::Incident, TicketKind::PassengerConcern], true) || ($input['category'] ?? null) === 'safety',
            ]);
            foreach ($request->file('files', []) as $file) {
                Uploads::attach($ticket, $file, $me);
            }

            return $ticket;
        });

        return $this->data(TicketResource::make($ticket->fresh()), 201);
    }
}
