<?php

namespace App\Http\Middleware;

use App\Enums\StaffRole;
use App\Exceptions\ApiError;
use Closure;
use Illuminate\Http\Request;

class EnsureStaff
{
    public function handle(Request $request, Closure $next, string ...$roles)
    {
        $role = $request->user()->staff_role;
        if (! $role || ($roles !== [] && $role !== StaffRole::Admin && ! in_array($role->value, $roles, true))) {
            throw new ApiError('not_allowed', 'You are not allowed to do this.', 403);
        }

        return $next($request);
    }
}
