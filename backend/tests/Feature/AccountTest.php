<?php

namespace Tests\Feature;

use App\Models\User;
use Firebase\JWT\JWT;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class AccountTest extends TestCase
{
    private const DEVICE = ['app' => 'passenger', 'platform' => 'android', 'name' => 'Samsung A54', 'app_version' => '1.1.0', 'push_token' => 'push-1'];

    public function test_sign_up_confirm_phone_and_sign_out(): void
    {
        $answer = $this->as(null, 'POST', 'auth/register', ['name' => 'Ahmed Mohamed', 'phone' => '010 1234 5678', 'email' => 'Ahmed@Example.com', 'password' => 'secret-pass', 'password_confirmation' => 'secret-pass', 'role' => 'passenger', 'device' => self::DEVICE])->assertCreated();
        $answer->assertJsonPath('data.user.phone', '+201012345678')->assertJsonPath('data.user.email', 'ahmed@example.com')->assertJsonPath('data.user.phone_verified', false)->assertJsonPath('data.user.is_passenger', true);
        $user = User::first();

        $this->as($user, 'POST', 'trips', $this->tripData())->assertForbidden()->assertJsonPath('error', 'phone_not_verified');
        $this->as($user, 'POST', 'me/code/confirm', ['channel' => 'phone', 'code' => '000000'])->assertStatus(422)->assertJsonPath('error', 'wrong_code');
        $this->as($user, 'POST', 'me/code/confirm', ['channel' => 'phone', 'code' => $this->codeFor('+201012345678')])->assertOk()->assertJsonPath('data.phone_verified', true);

        $token = $answer->json('data.token');
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->postJson('/api/v1/auth/logout')->assertOk();
        $this->flushHeaders();
        $this->as($this->person(), 'POST', 'auth/logout')->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($token)->getJson('/api/v1/me')->assertUnauthorized();
        $this->assertNull($user->devices()->first()->push_token);
    }

    public function test_sign_in_is_checked_and_limited(): void
    {
        $user = $this->person(['password' => 'secret-pass', 'email' => 'a@example.com']);
        $this->as(null, 'POST', 'auth/login', ['login' => 'A@example.com', 'password' => 'secret-pass', 'device' => self::DEVICE])->assertOk()->assertJsonStructure(['data' => ['token', 'user']]);
        $this->as(null, 'POST', 'auth/login', ['login' => $user->phone, 'password' => 'secret-pass', 'device' => self::DEVICE])->assertOk();
        for ($i = 0; $i < 10; $i++) {
            $last = $this->as(null, 'POST', 'auth/login', ['login' => 'b@example.com', 'password' => 'nope', 'device' => self::DEVICE]);
        }
        $last->assertUnauthorized()->assertJsonPath('error', 'wrong_login');
        $this->as(null, 'POST', 'auth/login', ['login' => 'b@example.com', 'password' => 'nope', 'device' => self::DEVICE])->assertStatus(429);
    }

    public function test_suspended_people_are_stopped(): void
    {
        $user = $this->person(['password' => 'secret-pass', 'status' => 'suspended']);
        $this->as(null, 'POST', 'auth/login', ['login' => $user->phone, 'password' => 'secret-pass', 'device' => self::DEVICE])->assertForbidden();
        $this->as($user, 'GET', 'me')->assertForbidden()->assertJsonPath('error', 'suspended');
    }

    public function test_two_step_sign_in_with_code_and_backup_code(): void
    {
        $user = $this->person(['password' => 'secret-pass']);
        $this->as($user, 'POST', 'me/two-factor', ['method' => 'sms'])->assertOk();
        $backup = $this->as($user, 'POST', 'me/two-factor/confirm', ['method' => 'sms', 'code' => $this->codeFor($user->phone)])->assertOk()->json('data.backup_codes');
        $this->assertCount(8, $backup);

        $this->nextCode();
        $first = $this->as(null, 'POST', 'auth/login', ['login' => $user->phone, 'password' => 'secret-pass', 'device' => self::DEVICE])->assertOk()->assertJsonPath('data.two_factor_required', true)->assertJsonMissingPath('data.token');
        $this->as(null, 'POST', 'auth/two-factor', ['challenge' => $first->json('data.challenge'), 'code' => '000000', 'device' => self::DEVICE])->assertStatus(422);
        $this->as(null, 'POST', 'auth/two-factor', ['challenge' => $first->json('data.challenge'), 'code' => $this->codeFor($user->phone), 'device' => self::DEVICE])->assertOk()->assertJsonStructure(['data' => ['token']]);

        foreach ([200, 422] as $expected) { // A backup code works only once.
            $this->nextCode();
            $challenge = $this->as(null, 'POST', 'auth/login', ['login' => $user->phone, 'password' => 'secret-pass', 'device' => self::DEVICE])->json('data.challenge');
            $this->as(null, 'POST', 'auth/two-factor', ['challenge' => $challenge, 'code' => $backup[0], 'device' => self::DEVICE])->assertStatus($expected);
        }
        $this->as($user, 'DELETE', 'me/two-factor', ['password' => 'wrong'])->assertStatus(422);
        $this->as($user, 'DELETE', 'me/two-factor', ['password' => 'secret-pass'])->assertOk();
    }

    public function test_reset_password(): void
    {
        $user = $this->person(['password' => 'secret-pass']);
        $this->token($user);
        $this->as(null, 'POST', 'auth/forgot-password', ['login' => '+201999999999'])->assertOk();
        $this->assertSame([], $this->sms);
        $this->as(null, 'POST', 'auth/forgot-password', ['login' => $user->phone])->assertOk();
        $this->as(null, 'POST', 'auth/reset-password', ['login' => $user->phone, 'code' => $this->codeFor($user->phone), 'password' => 'new-secret', 'password_confirmation' => 'new-secret'])->assertOk();
        $this->assertSame(0, $user->tokens()->count());
        $this->as(null, 'POST', 'auth/login', ['login' => $user->phone, 'password' => 'new-secret', 'device' => self::DEVICE])->assertOk();
    }

    public function test_a_code_stops_working_after_five_wrong_tries(): void
    {
        $user = $this->person(['password' => 'secret-pass']);
        $this->as($user, 'POST', 'me/code', ['channel' => 'phone', 'value' => '01055555555'])->assertOk();
        $code = $this->codeFor('+201055555555');
        for ($i = 0; $i < 5; $i++) {
            $this->as($user, 'POST', 'me/code/confirm', ['channel' => 'phone', 'value' => '01055555555', 'code' => $code === '111111' ? '222222' : '111111'])->assertStatus(422);
        }
        $this->as($user, 'POST', 'me/code/confirm', ['channel' => 'phone', 'value' => '01055555555', 'code' => $code])->assertStatus(422);
        $this->as($user, 'POST', 'me/code', ['channel' => 'phone', 'value' => '01055555555'])->assertStatus(429);
        $this->nextCode();
        $this->as($user, 'POST', 'me/code', ['channel' => 'phone', 'value' => '01055555555'])->assertOk();
        $this->as($user, 'POST', 'me/code/confirm', ['channel' => 'phone', 'value' => '01055555555', 'code' => $this->codeFor('+201055555555')])->assertOk()->assertJsonPath('data.phone', '+201055555555');
    }

    public function test_google_sign_in(): void
    {
        $key = openssl_pkey_new(['private_key_bits' => 2048]);
        $rsa = openssl_pkey_get_details($key)['rsa'];
        $encode = fn ($bytes) => rtrim(strtr(base64_encode($bytes), '+/', '-_'), '=');
        Http::fake(['www.googleapis.com/*' => Http::response(['keys' => [['kty' => 'RSA', 'kid' => 'k1', 'use' => 'sig', 'alg' => 'RS256', 'n' => $encode($rsa['n']), 'e' => $encode($rsa['e'])]]])]);
        $token = fn (array $more = []) => JWT::encode($more + ['iss' => 'https://accounts.google.com', 'aud' => 'test-client', 'sub' => '1234', 'email' => 'mona@example.com', 'email_verified' => true, 'name' => 'Mona Ali', 'exp' => time() + 600], $key, 'RS256', 'k1');
        $try = fn (string $jwt) => $this->as(null, 'POST', 'auth/google', ['id_token' => $jwt, 'role' => 'passenger', 'device' => self::DEVICE]);

        $try($token())->assertOk()->assertJsonPath('data.user.email', 'mona@example.com')->assertJsonPath('data.user.has_password', false);
        $try($token())->assertOk();
        $this->assertSame(1, User::count());
        $try($token(['aud' => 'another-app']))->assertUnauthorized();
        $try($token(['iss' => 'https://evil.example']))->assertUnauthorized();
        $try($token(['exp' => time() - 600]))->assertUnauthorized();
        $try('not-a-token')->assertUnauthorized();

        // An email that nobody confirmed is not joined to the Google account.
        User::factory()->create(['email' => 'taken@example.com', 'email_verified_at' => null]);
        $try($token(['sub' => '99', 'email' => 'taken@example.com']))->assertConflict()->assertJsonPath('error', 'email_not_verified');
    }

    public function test_profile_settings_and_devices(): void
    {
        $user = $this->person(['password' => 'secret-pass']);
        $this->as($user, 'GET', 'me')->assertOk();
        $this->as($user, 'PATCH', 'me', ['name' => 'Ahmed M.', 'username' => 'ahmed_m', 'date_of_birth' => '1998-05-12', 'staff_role' => 'admin'])->assertOk()->assertJsonPath('data.name', 'Ahmed M.')->assertJsonPath('data.staff_role', null);
        $this->as($user, 'POST', 'me/avatar', ['photo' => UploadedFile::fake()->image('me.jpg', 200, 200)])->assertOk();
        $this->assertNotNull($user->fresh()->avatar_path);
        $this->as($user, 'GET', 'me/settings')->assertOk();
        $this->as($user, 'PATCH', 'me/settings', ['locale' => 'ar', 'theme' => 'dark', 'text_size' => 'large', 'high_contrast' => true])->assertOk()->assertJsonPath('data.theme', 'dark');
        $this->as($user, 'GET', 'me/notification-preferences')->assertOk()->assertJsonPath('data.messages', true);
        $this->as($user, 'PUT', 'me/notification-preferences', ['topics' => ['offers' => false]])->assertOk()->assertJsonPath('data.offers', false)->assertJsonPath('data.messages', true);

        $other = $this->as(null, 'POST', 'auth/login', ['login' => $user->phone, 'password' => 'secret-pass', 'device' => self::DEVICE])->json('data.token');
        $devices = $this->as($user, 'GET', 'me/devices')->assertOk()->assertJsonCount(1, 'data')->json('data');
        $this->as($user, 'PATCH', 'me/devices/current', ['push_token' => 'push-2'])->assertOk();
        $this->as($user, 'DELETE', 'me/devices/'.$devices[0]['id'])->assertOk();
        $this->app['auth']->forgetGuards();
        $this->withToken($other)->getJson('/api/v1/me')->assertUnauthorized();
        $this->flushHeaders();
        $this->as($user, 'DELETE', 'me/devices/others')->assertOk();
        $this->as($user, 'PUT', 'me/password', ['current_password' => 'wrong', 'password' => 'another-pass', 'password_confirmation' => 'another-pass'])->assertStatus(422);
        $this->as($user, 'PUT', 'me/password', ['current_password' => 'secret-pass', 'password' => 'another-pass', 'password_confirmation' => 'another-pass'])->assertOk();
        $this->as($user, 'GET', 'me/data')->assertOk()->assertJsonMissingPath('data.account.password');
    }

    public function test_pause_and_delete_the_account(): void
    {
        $user = $this->person(['password' => 'secret-pass']);
        $this->as($user, 'POST', 'me/pause', ['until' => now()->addWeek()->toIso8601String()])->assertOk()->assertJsonPath('data.status', 'paused');
        $this->as($user, 'POST', 'trips', $this->tripData())->assertForbidden()->assertJsonPath('error', 'paused');
        $this->as($user, 'POST', 'me/resume')->assertOk()->assertJsonPath('data.status', 'active');

        $user->savedPlaces()->create(['name' => 'Home', 'address' => 'x', 'latitude' => 30, 'longitude' => 31]);
        $this->as($user, 'DELETE', 'me', ['password' => 'secret-pass', 'reason' => 'other'])->assertOk()->assertJsonPath('data.status', 'deletion_requested');
        $this->artisan('maak:daily')->assertSuccessful();
        $this->assertNotNull($user->fresh()->phone);
        $this->travel(31)->days();
        $this->artisan('maak:daily')->assertSuccessful();
        $gone = User::withTrashed()->find($user->id);
        $this->assertTrue($gone->trashed());
        $this->assertNull($gone->phone);
        $this->assertSame(0, $user->savedPlaces()->count());
    }

    public function test_a_deleted_driver_leaves_no_personal_data(): void
    {
        $driver = $this->readyDriver();
        $driver->user->update(['password' => 'secret-pass']);
        $this->as($driver->user, 'DELETE', 'me', ['password' => 'secret-pass'])->assertOk();
        $this->travel(31)->days();
        $this->artisan('maak:daily')->assertSuccessful();
        $gone = \App\Models\Driver::withTrashed()->find($driver->id);
        $this->assertTrue($gone->trashed());
        $this->assertNull($gone->national_id);
        $this->assertSame(0, $gone->documents()->count());
    }

    public function test_lists_and_versions(): void
    {
        $this->as(null, 'GET', 'catalog')->assertOk()->assertJsonPath('data.vehicle_types.2.name', 'Accessible Van')->assertJsonStructure(['data' => ['accessibility_options', 'cancellation_reasons', 'rating_tags', 'quick_messages', 'ticket_categories', 'banks', 'service_areas', 'settings']]);
        $this->getJson('/api/v1/catalog', ['Accept-Language' => 'ar'])->assertJsonPath('data.vehicle_types.2.name', 'فان مهيأة');
        $this->as(null, 'GET', 'faqs?audience=driver')->assertOk()->assertJsonCount(5, 'data');
        $this->as(null, 'GET', 'safety-guides')->assertOk();
        $this->as(null, 'GET', 'version?app=driver&platform=android&version=0.9')->assertOk()->assertJsonPath('data.must_update', true);

        $this->as(null, 'GET', 'legal/terms?audience=passenger')->assertNotFound();
        $document = \App\Models\LegalDocument::create(['type' => 'terms', 'audience' => 'passenger', 'version' => '1.0', 'body_en' => 'Terms', 'body_ar' => 'الشروط', 'published_at' => now()->subDay()]);
        $this->as(null, 'GET', 'legal/terms?audience=passenger')->assertOk()->assertJsonPath('data.body', 'Terms');
        $this->as($this->person(), 'POST', "legal/{$document->id}/accept")->assertOk();
    }

    public function test_messages_are_in_arabic_and_every_sentence_is_translated(): void
    {
        $this->postJson('/api/v1/auth/login', [], ['Accept-Language' => 'ar'])->assertStatus(422)->assertJsonPath('errors.password.0', 'كلمة المرور مطلوب.');
        $this->getJson('/api/v1/me', ['Accept-Language' => 'ar'])->assertJsonPath('message', 'سجّل الدخول أولًا.');

        $arabic = json_decode(file_get_contents(lang_path('ar.json')), true);
        $missing = [];
        foreach (new \RecursiveIteratorIterator(new \RecursiveDirectoryIterator(app_path())) as $file) {
            if ($file->getExtension() !== 'php') {
                continue;
            }
            preg_match_all("/(?:ApiError\('\w+', |__\(|->done\(|tellPassenger\(\\\$trip, )'((?:[^'\\\\]|\\\\.)*)'/", file_get_contents($file), $found);
            foreach ($found[1] as $text) {
                $text = str_replace("\\'", "'", $text);
                isset($arabic[$text]) || $missing[] = $text;
            }
        }
        $this->assertSame([], array_unique($missing));
    }
}
