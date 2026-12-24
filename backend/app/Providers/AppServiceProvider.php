<?php

namespace App\Providers;

use App\Contracts\PaymentGateway;
use App\Contracts\PushSender;
use App\Contracts\SmsSender;
use App\Services\LogPushSender;
use App\Services\LogSmsSender;
use App\Services\TestPaymentGateway;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;
use Illuminate\Support\Str;

class AppServiceProvider extends ServiceProvider
{
    /** Swap these three classes when you connect the real companies. Nothing else has to change. */
    public array $singletons = [
        SmsSender::class => LogSmsSender::class,
        PushSender::class => LogPushSender::class,
        PaymentGateway::class => TestPaymentGateway::class,
    ];

    public function boot(): void
    {
        Model::preventSilentlyDiscardingAttributes(! $this->app->isProduction());

        RateLimiter::for('api', fn (Request $request) => Limit::perMinute(240)->by($request->user()->id));
        RateLimiter::for('auth', fn (Request $request) => [
            Limit::perMinute(10)->by('person:'.Str::lower((string) ($request->input('login') ?? $request->input('phone') ?? $request->input('challenge'))).'|'.$request->ip()),
            Limit::perMinute(30)->by('ip:'.$request->ip()),
        ]);
    }
}
