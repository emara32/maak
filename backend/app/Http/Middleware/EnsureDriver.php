<?php

namespace App\Http\Middleware;

use App\Exceptions\ApiError;
use Closure;
use Illuminate\Http\Request;

class EnsureDriver
{
    public function handle(Request $request, Closure $next)
    {
        if (! $request->user()->driver) {
            throw new ApiError('not_a_driver', 'Create your driver profile first.', 403);
        }

        return $next($request);
    }
}
