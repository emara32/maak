<?php

namespace App\Http\Middleware;

use App\Enums\UserStatus;
use App\Exceptions\ApiError;
use App\Models\Device;
use Closure;
use Illuminate\Http\Request;

/** Stops suspended people everywhere, and paused people where "active" is asked for. */
class EnsureAccountActive
{
    public function handle(Request $request, Closure $next, string $level = 'any')
    {
        $user = $request->user();
        if ($user->status === UserStatus::Suspended) {
            throw new ApiError('suspended', 'Your account is suspended. Contact support.', 403);
        }
        if ($level === 'active' && $user->status !== UserStatus::Active) {
            throw new ApiError('paused', 'Turn your account back on first.', 403);
        }
        if (! $user->last_seen_at || $user->last_seen_at->lt(now()->subMinutes(5))) {
            $user->forceFill(['last_seen_at' => now()])->saveQuietly();
            Device::where('access_token_id', $user->currentAccessToken()->id ?? 0)->update(['last_active_at' => now()]);
        }

        return $next($request);
    }
}
