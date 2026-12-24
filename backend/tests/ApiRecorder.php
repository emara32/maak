<?php

namespace Tests;

use Illuminate\Testing\TestResponse;

/** With API_DOCS=1, saves each tested request and answer. docs/build.php turns them into the API guide. */
class ApiRecorder
{
    public static function add(string $method, string $path, array $data, TestResponse $response, bool $signedIn, string $test): void
    {
        if (! getenv('API_DOCS')) {
            return;
        }
        $route = request()->route();
        file_put_contents(__DIR__.'/../storage/app/api-examples.jsonl', json_encode([
            'method' => strtoupper($method), 'uri' => $route?->uri(), 'path' => $path, 'data' => $data, 'signed_in' => $signedIn, 'test' => $test,
            'status' => $response->getStatusCode(), 'answer' => $response->headers->get('Content-Type') === 'application/json' ? json_decode($response->getContent(), true) : '(file)',
        ], JSON_INVALID_UTF8_SUBSTITUTE | JSON_PARTIAL_OUTPUT_ON_ERROR | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES)."\n", FILE_APPEND);
    }
}
