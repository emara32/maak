<?php

namespace App\Http\Controllers\Api;

use App\Enums\TripStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\RatingResource;
use App\Models\Rating;
use App\Models\RatingTag;
use App\Models\Trip;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class RatingController extends Controller
{
    /** The passenger rates the driver, or the driver rates the passenger. */
    public function store(Request $request, Trip $trip): JsonResponse
    {
        $me = $this->me();
        $isDriver = $trip->driver?->user_id === $me->id;
        abort_unless($isDriver || $trip->hasPassengerSide($me), 404);
        $about = $isDriver ? 'passenger' : 'driver';
        $input = $request->validate([
            'stars' => ['required', 'integer', 'between:1,5'],
            'comment' => ['nullable', 'string', 'max:1000'],
            'tags' => ['nullable', 'array'],
            'tags.*' => [Rule::exists('rating_tags', 'key')->where('about', $about)],
        ]);
        if ($trip->status !== TripStatus::Completed || $trip->completed_at->lt(now()->subDays(14))) {
            throw new ApiError('rating_closed', 'You can rate up to 14 days after a completed trip.', 409);
        }

        try {
            $rating = DB::transaction(function () use ($trip, $me, $about, $input) {
                $rated = $about === 'driver' ? $trip->driver->user : $trip->passenger;
                $rating = Rating::create(['trip_id' => $trip->id, 'rater_id' => $me->id, 'rated_id' => $rated->id, 'about' => $about, 'stars' => $input['stars'], 'comment' => $input['comment'] ?? null]);
                $rating->tags()->sync(RatingTag::where('about', $about)->whereIn('key', $input['tags'] ?? [])->pluck('id'));

                $all = Rating::where(['rated_id' => $rated->id, 'about' => $about]);
                $profile = $about === 'driver' ? $trip->driver : $rated->passengerProfile()->firstOrCreate();
                $profile->forceFill(['rating_average' => round((float) $all->avg('stars'), 2), 'rating_count' => $all->count()])->save();

                return $rating;
            });
        } catch (UniqueConstraintViolationException) {
            throw new ApiError('already_rated', 'You already rated this trip.', 409);
        }

        return $this->data(RatingResource::make($rating->load(['tags', 'rater'])), 201);
    }
}
