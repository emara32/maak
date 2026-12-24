<?php

namespace Tests\Feature;

use App\Enums\DocumentType;
use App\Enums\WalletTransactionType;
use App\Models\Bank;
use App\Models\Document;
use App\Models\Rating;
use App\Models\ServiceArea;
use App\Models\Trip;
use Illuminate\Http\UploadedFile;
use Tests\TestCase;

class DriverTest extends TestCase
{
    public function test_from_application_to_online(): void
    {
        $user = $this->person();
        $staff = $this->staff('reviewer');
        $this->as($user, 'GET', 'driver')->assertForbidden()->assertJsonPath('error', 'not_a_driver');
        $id = $this->as($user, 'POST', 'driver', ['national_id' => '29805120101234', 'bio' => 'Two years with accessible vans', 'languages' => ['arabic', 'sign_language']])->assertCreated()->assertJsonPath('data.status', 'draft')->json('data.id');
        $this->as($this->person(), 'POST', 'driver', ['national_id' => '29805120101234'])->assertConflict()->assertJsonPath('error', 'id_used');
        $this->as($user, 'PATCH', 'driver', ['bio' => 'Three years'])->assertOk()->assertJsonPath('data.bio', 'Three years');
        $this->as($user, 'POST', 'driver/submit')->assertStatus(422)->assertJsonPath('error', 'form_incomplete');

        $vehicle = $this->as($user, 'POST', 'driver/vehicles', ['type' => 'accessible_van', 'make_model' => 'Toyota Hiace', 'model_year' => 2024, 'color' => 'White', 'plate_number' => 'ABC 1234', 'wheelchair_places' => 1, 'accepts_folding_wheelchair' => true, 'wheelchair_entry' => 'rear', 'ramp_width_cm' => 80, 'ramp_max_weight_kg' => 250, 'features' => ['ramp', 'straps']])->assertCreated()->assertJsonPath('data.is_active', true)->json('data.id');
        $photo = $this->as($user, 'POST', "driver/vehicles/{$vehicle}/photos", ['position' => 'front', 'photo' => UploadedFile::fake()->image('front.jpg')])->assertCreated()->json('data.photos.0.id');
        $this->as($user, 'GET', "files/vehicle-photos/{$photo}")->assertOk();
        foreach (DocumentType::cases() as $type) {
            $forVehicle = in_array($type->value, ['vehicle_registration', 'ramp_inspection', 'insurance'], true);
            $this->as($user, 'POST', 'driver/documents', array_filter(['type' => $type->value, 'vehicle_id' => $forVehicle ? $vehicle : null, 'expires_on' => $type->value === 'profile_photo' ? null : today()->addYear()->toDateString()]) + ['front' => UploadedFile::fake()->create('a.pdf', 100, 'application/pdf')])->assertCreated();
        }
        $this->as($user, 'GET', 'driver/documents')->assertOk()->assertJsonCount(7, 'data');
        $this->as($user, 'POST', 'driver/submit')->assertOk()->assertJsonPath('data.status', 'pending');
        $this->as($user, 'PUT', 'driver/online', ['online' => true, 'latitude' => 30.05, 'longitude' => 31.33])->assertForbidden()->assertJsonPath('error', 'not_approved');

        // Review
        $this->as($user, 'GET', 'staff/drivers')->assertForbidden();
        $this->as($staff, 'GET', 'staff/drivers?status=pending')->assertOk()->assertJsonPath('data.0.id', $id);
        $this->as($staff, 'GET', "staff/drivers/{$id}")->assertOk()->assertJsonPath('data.national_id', '29805120101234');
        $this->as($staff, 'POST', "staff/drivers/{$id}/status", ['status' => 'approved'])->assertConflict();
        $rows = $this->as($staff, 'GET', 'staff/documents')->assertOk()->assertJsonCount(7, 'data')->json('data');
        $this->as($staff, 'GET', "files/documents/{$rows[0]['id']}/front")->assertOk();
        $this->as($this->person(), 'GET', "files/documents/{$rows[0]['id']}/front")->assertNotFound();
        $this->as($staff, 'POST', "staff/documents/{$rows[0]['id']}/review", ['status' => 'rejected', 'reason' => 'The photo is blurry'])->assertOk();
        $this->as($user, 'GET', 'notifications')->assertJsonPath('data.0.body', 'The photo is blurry');
        foreach ($rows as $row) {
            $this->as($staff, 'POST', "staff/documents/{$row['id']}/review", ['status' => 'approved'])->assertOk();
        }
        $this->as($staff, 'POST', "staff/vehicles/{$vehicle}/review", ['status' => 'approved', 'features' => [['key' => 'ramp', 'status' => 'approved', 'approved_until' => today()->addYear()->toDateString()], ['key' => 'straps', 'status' => 'approved']]])->assertOk();
        $this->as($staff, 'POST', "staff/drivers/{$id}/status", ['status' => 'approved'])->assertOk();

        $this->as($user, 'POST', 'driver/training/finish')->assertOk();
        $this->as($user, 'PUT', 'driver/online', ['online' => true, 'latitude' => 30.05, 'longitude' => 31.33])->assertOk()->assertJsonPath('data.is_online', true);
        $this->as($user, 'PUT', 'driver/online', ['online' => false])->assertOk()->assertJsonPath('data.is_online', false);

        // A new plate must be reviewed again. A new color does not.
        $this->as($user, 'PATCH', "driver/vehicles/{$vehicle}", ['color' => 'Silver'])->assertJsonPath('data.status', 'approved');
        $this->as($user, 'PATCH', "driver/vehicles/{$vehicle}", ['plate_number' => 'XYZ 999'])->assertJsonPath('data.status', 'pending');
        $this->as($user, 'PUT', "driver/vehicles/{$vehicle}/active")->assertConflict();
        $this->as($user, 'PUT', 'driver/online', ['online' => true, 'latitude' => 30.05, 'longitude' => 31.33])->assertForbidden()->assertJsonPath('error', 'no_vehicle');

        $this->as($staff, 'POST', "staff/drivers/{$id}/status", ['status' => 'on_hold', 'reason' => 'Safety check'])->assertOk()->assertJsonPath('data.status_reason', 'Safety check');
    }

    public function test_an_expired_document_stops_work(): void
    {
        $driver = $this->readyDriver(['is_online' => false]);
        $go = ['online' => true, 'latitude' => 30.05, 'longitude' => 31.33];
        $this->as($driver->user, 'PUT', 'driver/online', $go)->assertOk();
        $this->as($driver->user, 'PUT', 'driver/online', ['online' => false])->assertOk();
        $driver->documents()->where('type', 'insurance')->update(['expires_on' => today()->subDay()]);
        $this->as($driver->user, 'PUT', 'driver/online', $go)->assertForbidden()->assertJsonPath('error', 'documents_expired');
        $this->as($driver->user, 'GET', 'driver')->assertJsonPath('data.missing_documents.0', 'insurance');
        $driver->documents()->where('type', 'driving_license')->update(['expires_on' => today()->addDays(7)]);
        $this->artisan('maak:daily');
        $this->as($driver->user, 'GET', 'notifications')->assertJsonPath('data.0.title', 'A document expires soon');
    }

    public function test_settings_hours_areas_and_services(): void
    {
        $driver = $this->readyDriver();
        $me = $driver->user;
        $vehicle = $driver->activeVehicle->id;
        $this->as($me, 'GET', 'driver')->assertOk();
        $this->as($me, 'GET', 'driver/settings')->assertOk();
        $this->as($me, 'PATCH', 'driver/settings', ['max_pickup_km' => 8, 'auto_accept' => false, 'daily_goal' => 600, 'map_app' => 'phone'])->assertOk()->assertJsonPath('data.max_pickup_km', 8);
        $this->as($me, 'PATCH', 'driver/settings', ['accepts_cash' => false, 'accepts_card' => false, 'accepts_wallet' => false])->assertJsonPath('data.accepts_cash', true);
        $this->as($me, 'PUT', 'driver/hours', ['days' => [['weekday' => 0, 'is_working' => true, 'starts_at' => '06:00', 'ends_at' => '14:00'], ['weekday' => 5, 'is_working' => false]]])->assertOk()->assertJsonPath('data.0.ends_at', '14:00');
        $this->as($me, 'GET', 'driver/hours')->assertJsonCount(2, 'data');
        $this->as($me, 'PUT', 'driver/areas', ['area_ids' => ServiceArea::limit(2)->pluck('id')->all()])->assertOk()->assertJsonCount(2, 'data');
        $this->as($me, 'GET', 'driver/demand')->assertOk()->assertJsonCount(4, 'data');
        $this->as($me, 'GET', 'driver/vehicles')->assertOk()->assertJsonCount(1, 'data');
        foreach ([1, 2] as $time) { // Choosing the same vehicle again keeps it active.
            $this->as($me, 'PUT', "driver/vehicles/{$vehicle}/active")->assertOk()->assertJsonPath('data.0.is_active', true);
        }
        $service = $this->as($me, 'POST', "driver/vehicles/{$vehicle}/services", ['kind' => 'oil_change', 'due_at_km' => 49000])->assertCreated()->json('data.id');
        $this->as($me, 'PATCH', "driver/vehicles/{$vehicle}/services/{$service}", ['done_on' => today()->toDateString(), 'done_at_km' => 48900])->assertOk();
        $this->as($me, 'GET', "driver/vehicles/{$vehicle}/services")->assertJsonCount(1, 'data.history');
        $this->as($this->readyDriver()->user, 'GET', "driver/vehicles/{$vehicle}/services")->assertNotFound();
        $this->as($me, 'DELETE', "driver/vehicles/{$vehicle}/services/{$service}")->assertOk();

        // Working hours end: the shift closes by itself.
        $driver->settings->update(['offline_when_hours_end' => true]);
        $sunday = now('Africa/Cairo')->next('Sunday')->setTime(14, 0);
        $this->travelTo($sunday);
        $driver->update(['located_at' => now()]);
        $this->artisan('maak:minute');
        $this->assertFalse($driver->fresh()->is_online);
    }

    public function test_wallet_withdrawals_and_weekly_payout(): void
    {
        $driver = $this->readyDriver();
        $me = $driver->user;
        $finance = $this->staff('finance');
        $driver->wallet->add(WalletTransactionType::Correction, '500.00', note: 'Test');

        $this->as($me, 'POST', 'driver/payouts', ['amount' => 100])->assertConflict()->assertJsonPath('error', 'no_account');
        $this->as($me, 'POST', 'driver/payout-accounts', ['type' => 'bank', 'bank_id' => Bank::first()->id, 'account_name' => 'Khaled', 'account_number' => 'EG12'])->assertStatus(422);
        $account = $this->as($me, 'POST', 'driver/payout-accounts', ['type' => 'bank', 'bank_id' => Bank::first()->id, 'account_name' => 'Khaled Hassan', 'account_number' => 'EG38 0019 0005 0000 0000 2631 8000 2'])->assertCreated()->assertJsonPath('data.last_four', '0002')->assertJsonMissingPath('data.account_number')->json('data.id');
        $this->as($me, 'PUT', "driver/payout-accounts/{$account}/main")->assertConflict();
        $this->as($finance, 'POST', "staff/payout-accounts/{$account}/review", ['status' => 'approved'])->assertOk();
        $this->as($me, 'PUT', "driver/payout-accounts/{$account}/main")->assertOk();

        $this->as($me, 'POST', 'driver/payouts', ['amount' => 20])->assertStatus(422)->assertJsonPath('error', 'amount_too_small');
        $this->as($me, 'POST', 'driver/payouts', ['amount' => 501])->assertConflict()->assertJsonPath('error', 'balance_too_low');
        $payout = $this->as($me, 'POST', 'driver/payouts', ['amount' => 300])->assertCreated()->assertJsonPath('data.status', 'requested')->json('data.id');
        $this->as($me, 'POST', 'driver/payouts', ['amount' => 300])->assertConflict();
        $this->as($me, 'DELETE', "driver/payout-accounts/{$account}")->assertConflict();
        $this->as($me, 'DELETE', 'me')->assertStatus(422);

        $this->as($finance, 'GET', 'staff/payouts?status=requested')->assertOk()->assertJsonCount(1, 'data');
        $this->as($finance, 'POST', "staff/payouts/{$payout}/status", ['status' => 'failed', 'reason' => 'Wrong name'])->assertOk();
        $this->as($finance, 'POST', "staff/payouts/{$payout}/status", ['status' => 'received'])->assertConflict();
        $this->as($me, 'GET', 'driver/wallet')->assertOk()->assertJsonPath('data.balance', 500)->assertJsonPath('data.transactions.0.type', 'payout_returned');

        $this->travelTo(now('Africa/Cairo')->next('Sunday')->setTime(3, 15));
        $this->artisan('maak:daily');
        $this->artisan('maak:daily');
        $this->as($me, 'GET', 'driver/payouts')->assertOk()->assertJsonCount(2, 'data')->assertJsonPath('data.0.kind', 'automatic')->assertJsonPath('data.0.amount', 500);
        $this->as($finance, 'POST', "staff/payouts/{$driver->payouts()->latest('id')->first()->id}/status", ['status' => 'received', 'bank_reference' => 'BM-1'])->assertOk();
        $this->as($me, 'GET', 'driver/payout-accounts')->assertOk()->assertJsonCount(1, 'data');
        $this->as($me, 'DELETE', "driver/payout-accounts/{$account}")->assertOk();
        $this->assertEquals(0, (float) $driver->wallet->fresh()->balance);
        $this->assertEquals((float) $driver->wallet->fresh()->balance, (float) $driver->wallet->transactions()->sum('amount'));
    }

    public function test_earnings_and_reviews(): void
    {
        $this->travelTo(now('Africa/Cairo')->next('Wednesday')->setTime(12, 0));
        $driver = $this->readyDriver();
        $passenger = $this->person(['name' => 'Mariam Adel']);
        $make = fn ($at, $fare) => Trip::unguarded(fn () => Trip::create([
            'passenger_id' => $passenger->id, 'booked_by_id' => $passenger->id, 'driver_id' => $driver->id, 'vehicle_id' => $driver->activeVehicle->id, 'vehicle_type_id' => $driver->activeVehicle->vehicle_type_id,
            'status' => 'completed', 'pickup_name' => 'A', 'dropoff_name' => 'B', 'pickup_latitude' => 30, 'pickup_longitude' => 31, 'dropoff_latitude' => 30, 'dropoff_longitude' => 31,
            'estimated_km' => 5, 'estimated_minutes' => 10, 'estimated_fare' => $fare, 'total_fare' => $fare, 'service_fee' => $fare * 0.15, 'driver_earnings' => $fare * 0.85, 'completed_at' => $at,
        ]));
        $trip = $make(now(), 100);
        $make(now()->subDay(), 200);
        $make(now()->subWeeks(2), 400);
        // 00:30 in Cairo is still the day before in UTC. It must count for the Cairo day.
        $make(now('Africa/Cairo')->startOfDay()->addMinutes(30)->utc(), 60);

        $this->as($driver->user, 'GET', 'driver/earnings?period=day')->assertOk()->assertJsonPath('data.trips', 2)->assertJsonPath('data.earnings', 136)->assertJsonPath('data.online_hours', 1);
        $this->as($driver->user, 'GET', 'driver/earnings')->assertOk()->assertJsonPath('data.trips', 3)->assertJsonCount(7, 'data.days');
        $this->as($driver->user, 'GET', 'driver/earnings?period=month&date='.now()->toDateString())->assertOk();

        $rating = Rating::create(['trip_id' => $trip->id, 'rater_id' => $passenger->id, 'rated_id' => $driver->user_id, 'about' => 'driver', 'stars' => 2, 'comment' => 'Late']);
        $this->as($driver->user, 'GET', 'driver/ratings')->assertOk()->assertJsonPath('data.0.from', 'Mariam')->assertJsonPath('summary.stars.2', 1);
        $this->as($driver->user, 'POST', "driver/ratings/{$rating->id}/reply", ['reply' => 'Sorry, the road was closed.'])->assertOk();
        $this->as($driver->user, 'POST', "driver/ratings/{$rating->id}/reply", ['reply' => 'Again'])->assertConflict();
        $this->as($driver->user, 'POST', 'tickets', ['kind' => 'review_report', 'rating_id' => $rating->id, 'description' => 'Not my trip'])->assertCreated();
        $this->as($this->readyDriver()->user, 'POST', "driver/ratings/{$rating->id}/reply", ['reply' => 'Hi'])->assertNotFound();
    }
}
