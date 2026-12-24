<?php

namespace App\Http\Controllers\Api\Driver;

use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\RatingResource;
use App\Models\Rating;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RatingController extends Controller
{
    public function index(): JsonResponse
    {
        $all = Rating::where(['rated_id' => $this->me()->id, 'about' => 'driver', 'is_hidden' => false]);
        $page = (clone $all)->with(['tags', 'rater'])->latest('id')->paginate($this->perPage());
        $stars = (clone $all)->selectRaw('stars, count(*) as total')->groupBy('stars')->pluck('total', 'stars');

        return response()->json([
            'data' => RatingResource::collection($page->items()),
            'summary' => ['average' => $this->driver()->rating_average, 'count' => $this->driver()->rating_count, 'stars' => collect([5, 4, 3, 2, 1])->mapWithKeys(fn ($n) => [$n => (int) ($stars[$n] ?? 0)])],
            'meta' => ['current_page' => $page->currentPage(), 'last_page' => $page->lastPage()],
        ]);
    }

    public function reply(Request $request, int $rating): JsonResponse
    {
        $row = Rating::where(['rated_id' => $this->me()->id, 'about' => 'driver'])->findOrFail($rating);
        if ($row->reply !== null) {
            throw new ApiError('already_replied', 'You already replied to this review.', 409);
        }
        $row->update(['reply' => $request->validate(['reply' => ['required', 'string', 'max:500']])['reply'], 'replied_at' => now()]);

        return $this->data(RatingResource::make($row));
    }
}
