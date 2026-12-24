<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

/** Answers in the language of the Accept-Language header, or the language saved in the account. */
class SetLocale
{
    public function handle(Request $request, Closure $next)
    {
        $request->headers->set('Accept', 'application/json');
        $locale = $request->hasHeader('Accept-Language')
            ? $request->getPreferredLanguage(['ar', 'en'])
            : ($request->user('sanctum')?->settings?->locale ?? 'ar');
        app()->setLocale($locale);

        return $next($request);
    }
}
