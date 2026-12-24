<?php

use App\Http\Middleware\EnsureAccountActive;
use App\Http\Middleware\EnsureDriver;
use App\Http\Middleware\EnsureStaff;
use App\Http\Middleware\SetLocale;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->prependToGroup('api', SetLocale::class);
        $middleware->alias(['account' => EnsureAccountActive::class, 'driver' => EnsureDriver::class, 'staff' => EnsureStaff::class]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(fn (Request $request) => $request->is('api/*'));
        $answer = fn (string $message, string $error, int $status) => response()->json(['message' => __($message), 'error' => $error], $status);
        $exceptions->render(fn (AuthenticationException $e) => $answer('Sign in first.', 'signed_out', 401));
        $exceptions->render(fn (NotFoundHttpException $e) => $answer('We could not find this.', 'not_found', 404));
        $exceptions->render(fn (ThrottleRequestsException $e) => $answer('Too many tries. Wait a moment.', 'too_many_tries', 429)->withHeaders($e->getHeaders()));
    })->create();
