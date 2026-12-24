<?php

namespace Tests\Feature;

use App\Models\SosAlert;
use App\Models\Trip;
use Illuminate\Http\UploadedFile;
use Tests\TestCase;

class SafetyTest extends TestCase
{
    private function tripOf($passenger, $driver, string $status = 'in_progress'): Trip
    {
        return Trip::unguarded(fn () => Trip::create([
            'passenger_id' => $passenger->id, 'booked_by_id' => $passenger->id, 'driver_id' => $driver->id, 'vehicle_id' => $driver->activeVehicle->id, 'vehicle_type_id' => $driver->activeVehicle->vehicle_type_id, 'status' => $status,
            'pickup_name' => 'A', 'dropoff_name' => 'B', 'pickup_latitude' => 30, 'pickup_longitude' => 31, 'dropoff_latitude' => 30, 'dropoff_longitude' => 31, 'estimated_km' => 5, 'estimated_minutes' => 10, 'estimated_fare' => 100, 'started_at' => now(),
        ]));
    }

    public function test_sos_tells_the_contacts_once(): void
    {
        $user = $this->person(['name' => 'Ahmed Mohamed']);
        $trip = $this->tripOf($user, $this->readyDriver());
        $user->trustedContacts()->createMany([['name' => 'Sara', 'phone' => '+201066666666', 'is_primary' => true], ['name' => 'Ali', 'phone' => '+201077777777'], ['name' => 'Quiet', 'phone' => '+201088888888', 'notify_on_sos' => false]]);

        $answer = $this->as($user, 'POST', 'sos', ['latitude' => 30.05, 'longitude' => 31.33])->assertCreated()->assertJsonPath('data.trip_id', $trip->id)->assertJsonCount(2, 'data.contacts')->assertJsonPath('data.emergency_numbers.police', '122');
        $this->assertCount(2, $this->sms);
        $this->assertStringContainsString('30.05', $this->sms[0][1]);
        $this->as($user, 'POST', 'sos', ['latitude' => 30.06, 'longitude' => 31.33])->assertOk()->assertJsonPath('data.latitude', 30.06);
        $this->assertCount(2, $this->sms);
        $this->assertSame(1, SosAlert::count());

        $id = $answer->json('data.id');
        $this->as($this->person(), 'GET', "sos/{$id}")->assertNotFound();
        $staff = $this->staff('safety');
        $this->as($staff, 'GET', 'staff/summary')->assertOk()->assertJsonPath('data.open_sos', 1);
        $this->as($staff, 'GET', 'staff/sos?status=open')->assertOk()->assertJsonPath('data.0.user.phone', $user->phone);
        $this->as($staff, 'POST', "staff/sos/{$id}/status", ['status' => 'in_contact'])->assertOk();
        $this->as($user, 'POST', "sos/{$id}/safe")->assertOk();
        $this->as($staff, 'POST', "staff/sos/{$id}/status", ['status' => 'resolved', 'note' => 'She is home'])->assertOk();
        $seen = $this->as($user, 'GET', "sos/{$id}")->assertOk()->assertJsonPath('data.status', 'resolved')->json('data');
        $this->assertArrayNotHasKey('staff_note', $seen);
    }

    public function test_tickets_and_answers(): void
    {
        $passenger = $this->person();
        $driver = $this->readyDriver();
        $trip = $this->tripOf($passenger, $driver, 'completed');
        $id = $this->as($passenger, 'POST', 'tickets', ['kind' => 'trip_issue', 'category' => 'driver', 'trip_id' => $trip->id, 'description' => 'He did not help me', 'contact_method' => 'phone', 'files' => [UploadedFile::fake()->image('a.jpg')]])->assertCreated()->assertJsonCount(1, 'data.attachments')->assertJsonMissingPath('data.about_user')->json('data.id');
        $this->as($passenger, 'POST', 'tickets', ['kind' => 'passenger_report', 'category' => 'rude', 'trip_id' => $trip->id])->assertForbidden();
        $this->as($this->person(), 'POST', 'tickets', ['kind' => 'trip_issue', 'category' => 'driver', 'trip_id' => $trip->id])->assertNotFound();
        $this->as($driver->user, 'POST', 'tickets', ['kind' => 'passenger_concern', 'category' => 'unwell', 'trip_id' => $trip->id])->assertCreated()->assertJsonPath('data.is_urgent', true);
        $this->as($driver->user, 'POST', 'tickets', ['kind' => 'accident', 'description' => 'A car hit us from behind', 'has_injury' => false, 'details' => ['other_plate' => 'XYZ 1', 'police_called' => true], 'occurred_at' => now()->subHour()->toIso8601String(), 'location' => 'Salah Salem'])->assertCreated();
        $this->as($driver->user, 'GET', "tickets/{$id}")->assertNotFound();

        $staff = $this->staff('support');
        $this->as($staff, 'GET', 'staff/tickets')->assertOk()->assertJsonPath('data.0.is_urgent', true);
        $this->as($staff, 'PATCH', "staff/tickets/{$id}", ['status' => 'in_review', 'assigned_to' => $staff->id])->assertOk();
        $this->as($staff, 'POST', "tickets/{$id}/messages", ['body' => 'We are sorry. We will call you today.'])->assertCreated();
        $this->as($passenger, 'GET', "tickets/{$id}")->assertJsonPath('data.status', 'answered');
        $this->as($passenger, 'GET', "tickets/{$id}/messages")->assertOk()->assertJsonPath('data.0.sender', 'Support');
        $this->as($passenger, 'POST', "tickets/{$id}/messages", ['body' => 'Thank you'])->assertCreated();
        $this->as($passenger, 'GET', 'tickets')->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.status', 'in_review');
        $this->as($staff, 'PATCH', "staff/tickets/{$id}", ['status' => 'closed'])->assertOk();
        $this->as($passenger, 'POST', "tickets/{$id}/messages", ['body' => 'One more thing'])->assertConflict();
    }

    public function test_staff_limits_settings_and_suspension(): void
    {
        $admin = $this->staff();
        $support = $this->staff('support');
        $driver = $this->readyDriver();
        $this->as($support, 'GET', 'staff/settings')->assertForbidden();
        $this->as($support, 'GET', 'staff/drivers')->assertForbidden();
        $this->as($admin, 'GET', 'staff/settings')->assertOk();
        $this->as($admin, 'PUT', 'staff/settings/service_fee_percent', ['value' => 90])->assertStatus(422);
        $this->as($admin, 'PUT', 'staff/settings/service_fee_percent', ['value' => 12])->assertOk()->assertJsonPath('data.value', 12);
        $this->as($admin, 'POST', "staff/users/{$driver->user_id}/status", ['status' => 'suspended', 'reason' => 'Dangerous driving'])->assertOk();
        $this->assertFalse($driver->fresh()->is_online);
        $this->assertSame(0, $driver->user->tokens()->count());
        $this->as($admin, 'POST', "staff/users/{$support->id}/status", ['status' => 'suspended', 'reason' => 'x'])->assertForbidden();
        $this->assertDatabaseHas('staff_actions', ['action' => 'user.suspended', 'staff_id' => $admin->id]);
    }

    public function test_every_private_address_needs_a_sign_in(): void
    {
        $open = ['catalog', 'faqs', 'safety-guides', 'version', 'legal/{type}', 'shared/{token}'];
        foreach (app('router')->getRoutes() as $route) {
            $path = str_replace('api/v1/', '', $route->uri());
            if (! str_starts_with($route->uri(), 'api/v1/') || in_array($path, $open, true) || (str_starts_with($path, 'auth/') && $path !== 'auth/logout')) {
                continue;
            }
            $this->assertContains('auth:sanctum', $route->gatherMiddleware(), $route->uri());
            if (str_starts_with($path, 'staff/')) {
                $this->assertNotEmpty(preg_grep('/^staff/', $route->gatherMiddleware()), $route->uri());
            }
        }
    }
}
