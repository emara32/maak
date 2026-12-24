<?php

namespace App\Http\Controllers;

use App\Models\Driver;
use App\Models\User;
use Illuminate\Http\JsonResponse;

abstract class Controller
{
    protected function me(): User
    {
        return request()->user();
    }

    protected function driver(): Driver
    {
        return $this->me()->driver;
    }

    protected function done(string $message = 'Done.', int $status = 200): JsonResponse
    {
        return response()->json(['message' => __($message)], $status);
    }

    protected function data(mixed $data, int $status = 200): JsonResponse
    {
        return response()->json(['data' => $data], $status);
    }

    protected function perPage(): int
    {
        return min(50, max(1, (int) request('per_page', 20)));
    }
}
