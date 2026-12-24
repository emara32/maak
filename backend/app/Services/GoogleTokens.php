<?php

namespace App\Services;

use App\Exceptions\ApiError;
use Firebase\JWT\JWK;
use Firebase\JWT\JWT;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Throwable;

/** Checks the ID token that Google gave to the app. */
class GoogleTokens
{
    private const KEYS = 'https://www.googleapis.com/oauth2/v3/certs';

    /** @return array{id: string, email: ?string, email_verified: bool, name: ?string} */
    public function verify(string $token): array
    {
        $clients = config('maak.google_client_ids');
        if ($clients === []) {
            throw new ApiError('google_unavailable', 'Google sign-in is not available yet.', 503);
        }

        try {
            $keys = Cache::remember('google-keys', 3600, fn () => Http::timeout(5)->get(self::KEYS)->throw()->json());
            $claims = JWT::decode($token, JWK::parseKeySet($keys, 'RS256'));
        } catch (Throwable) {
            throw new ApiError('google_failed', 'Google could not confirm this sign-in. Try again.', 401);
        }

        $issuers = ['accounts.google.com', 'https://accounts.google.com'];
        if (! in_array($claims->iss ?? null, $issuers, true) || ! in_array($claims->aud ?? null, $clients, true) || empty($claims->sub)) {
            throw new ApiError('google_failed', 'Google could not confirm this sign-in. Try again.', 401);
        }

        return [
            'id' => (string) $claims->sub,
            'email' => isset($claims->email) ? mb_strtolower($claims->email) : null,
            'email_verified' => filter_var($claims->email_verified ?? false, FILTER_VALIDATE_BOOLEAN),
            'name' => $claims->name ?? null,
        ];
    }
}
