<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $category = $request->validate(['category' => ['nullable', 'in:rides,payments,account,updates']])['category'] ?? null;
        $locale = app()->getLocale();
        $page = $this->me()->notifications()
            ->when($category, fn ($q) => $q->where('data', 'like', '%"category":"'.$category.'"%'))
            ->paginate($this->perPage());

        return response()->json([
            'data' => collect($page->items())->map(fn ($row) => [
                'id' => $row->id, 'category' => $row->data['category'],
                'title' => $row->data['title'][$locale], 'body' => $row->data['body'][$locale],
                'trip_id' => $row->data['trip_id'] ?? null, 'ticket_id' => $row->data['ticket_id'] ?? null,
                'read_at' => $row->read_at, 'created_at' => $row->created_at,
            ]),
            'meta' => ['unread' => $this->me()->unreadNotifications()->count(), 'current_page' => $page->currentPage(), 'last_page' => $page->lastPage()],
        ]);
    }

    public function read(string $id): JsonResponse
    {
        $this->me()->notifications()->findOrFail($id)->markAsRead();

        return $this->done();
    }

    public function readAll(): JsonResponse
    {
        $this->me()->unreadNotifications()->update(['read_at' => now()]);

        return $this->done();
    }
}
