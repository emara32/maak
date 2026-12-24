<?php

namespace Tests;

use App\Contracts\SmsSender;
use App\Models\Driver;
use App\Models\User;
use Database\Seeders\CatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Illuminate\Support\Facades\Storage;
use Illuminate\Testing\TestResponse;

abstract class TestCase extends BaseTestCase
{
    use RefreshDatabase;

    /** @var list<array{string, string}> Messages that the app "sent". */
    public array $sms = [];

    private static int $phones = 10000;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('local');
        Storage::fake('public');
        $this->seed(CatalogSeeder::class);
        $this->app->instance(SmsSender::class, new class($this) implements SmsSender
        {
            public function __construct(private TestCase $test) {}

            public function send(string $phone, string $text): void
            {
                $this->test->sms[] = [$phone, $text];
            }
        });
    }

    /** Sends a request as this person, in English. */
    protected function as(?User $user, string $method, string $path, array $data = [], array $headers = []): TestResponse
    {
        $this->app['auth']->forgetGuards();
        $headers += ['Accept-Language' => 'en'];
        if ($user) {
            $headers['Authorization'] = 'Bearer '.$this->token($user);
        }
        $files = array_filter($data, fn ($value) => $value instanceof \Illuminate\Http\UploadedFile || (is_array($value) && reset($value) instanceof \Illuminate\Http\UploadedFile));
        $url = '/api/v1/'.$path;
        $response = $files ? $this->withHeaders($headers)->post($url, $data) : $this->json($method, $url, $data, $headers);
        $this->flushHeaders();
        ApiRecorder::add($method, $path, $files ? array_map(fn ($v) => $v instanceof \Illuminate\Http\UploadedFile ? '(file)' : (is_array($v) && reset($v) instanceof \Illuminate\Http\UploadedFile ? ['(file)'] : $v), $data) : $data, $response, (bool) $user, static::class);

        return $response;
    }

    private array $tokens = [];

    protected function token(User $user): string
    {
        return $this->tokens[$user->id] ??= $user->createToken('test')->plainTextToken;
    }

    protected function person(array $more = [], array $needs = []): User
    {
        $user = User::factory()->create($more + ['phone' => '+2010000'.(++self::$phones)]);
        $user->settings()->create(['locale' => 'en']);
        $profile = $user->passengerProfile()->create();
        $profile->accessibilityOptions()->sync(\App\Models\AccessibilityOption::whereIn('key', $needs)->pluck('id'));

        return $user;
    }

    protected function staff(string $role = 'admin'): User
    {
        return $this->person(['staff_role' => $role]);
    }

    /** An approved driver with an accessible van, online in Nasr City. */
    protected function readyDriver(array $more = [], string $type = 'accessible_van'): Driver
    {
        $user = $this->person();
        $driver = Driver::unguarded(fn () => Driver::create($more + [
            'user_id' => $user->id, 'status' => 'approved', 'national_id' => (string) random_int(10 ** 13, 10 ** 14 - 1),
            'is_online' => true, 'latitude' => 30.0600, 'longitude' => 31.3350, 'located_at' => now(),
        ]));
        $driver->settings()->create();
        $driver->wallet()->create();
        $driver->languages()->create(['language' => 'arabic']);
        $driver->shifts()->create(['started_at' => now()->subHour()]);
        $vehicle = $driver->vehicles()->make(['vehicle_type_id' => \App\Models\VehicleType::firstWhere('key', $type)->id, 'make_model' => 'Toyota Hiace', 'model_year' => 2024, 'color' => 'White', 'plate_number' => 'T '.(++self::$phones), 'is_active' => true]);
        $vehicle->forceFill(['status' => 'approved'])->save();
        foreach (\App\Models\VehicleFeature::whereIn('key', ['ramp', 'straps', 'low_step', 'extra_space'])->get() as $feature) {
            $vehicle->features()->attach($feature, ['status' => 'approved', 'approved_until' => today()->addYear()]);
        }
        foreach (\App\Enums\DocumentType::cases() as $document) {
            $driver->documents()->make(['type' => $document, 'front_path' => 'x.pdf', 'expires_on' => today()->addYear()])->forceFill(['status' => 'approved'])->save();
        }

        return $driver->fresh();
    }

    protected function tripData(array $more = []): array
    {
        return $more + [
            'pickup' => ['name' => 'Nasr City', 'address' => '12 El Nasr Street', 'latitude' => 30.0561, 'longitude' => 31.3300],
            'dropoff' => ['name' => 'Cairo University', 'address' => 'Main gate, Giza', 'latitude' => 30.0276, 'longitude' => 31.2101],
            'vehicle_type' => 'accessible_van', 'payment_type' => 'cash',
        ];
    }

    /** The last 6-digit code sent to this number. */
    protected function codeFor(string $phone): string
    {
        foreach (array_reverse($this->sms) as [$to, $text]) {
            if ($to === $phone && preg_match('/\d{6}/', $text, $match)) {
                return $match[0];
            }
        }
        $this->fail("No code was sent to {$phone}");
    }

    protected function nextCode(): void
    {
        $this->travel(61)->seconds();
    }
}
