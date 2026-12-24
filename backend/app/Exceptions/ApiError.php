<?php

namespace App\Exceptions;

use Illuminate\Contracts\Debug\ShouldntReport;
use Illuminate\Http\JsonResponse;
use RuntimeException;

/** A problem the app can explain to the person. "error" is a fixed code for the app to check. */
class ApiError extends RuntimeException implements ShouldntReport
{
    public function __construct(public readonly string $error, string $message, public readonly int $status = 422)
    {
        parent::__construct($message);
    }

    public function render(): JsonResponse
    {
        return response()->json(['message' => __($this->getMessage()), 'error' => $this->error], $this->status);
    }
}
