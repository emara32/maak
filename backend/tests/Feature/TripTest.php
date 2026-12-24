<?php

namespace Tests\Feature;

use App\Models\AppSetting;
use App\Models\Driver;
use App\Models\Trip;
use App\Models\User;
use App\Services\Dispatcher;
use Illuminate\Http\UploadedFile;
use Tests\TestCase;

class TripTest extends TestCase
{
    /** Books a trip and lets this driver accept it. */
    private function accepted(User $passenger, Driver $driver, array $more = []): Trip
    {
        $id = $this->as($passenger, 'POST', 'trips', $this->tripData($more))->assertCreated()->json('data.id');
        $offer = $this->as($driver->user, 'GET', 'driver/offer')->assertOk()->json('data.id');
        $this->as($driver->user, 'POST', "driver/offers/{$offer}/accept")->assertOk();

        return Trip::find($id);
    }

    private function drive(Trip $trip, Driver $driver, bool $finish = true): void
    {
        foreach (['arrive', 'board'] as $step) {
            $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/{$step}")->assertOk();
        }
        foreach (['ramp_down', 'help_offered', 'wheelchair_secured', 'seat_belt'] as $check) {
            $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/checks", ['step' => $check])->assertOk();
        }
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/start")->assertOk()->assertJsonPath('data.status', 'in_progress');
        if ($finish) {
            $this->travel(25)->minutes();
            $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/complete")->assertOk()->assertJsonPath('data.status', 'completed');
        }
    }

    private function card(User $user, string $token = 'tok_ok'): int
    {
        return $this->as($user, 'POST', 'me/payment-methods', ['type' => 'card', 'token' => $token])->assertCreated()->json('data.id');
    }

    public function test_a_whole_cash_trip(): void
    {
        $passenger = $this->person([], ['wheelchair_user', 'ramp', 'help_pickup']);
        $driver = $this->readyDriver();

        $options = $this->as($passenger, 'POST', 'trips/estimate', ['pickup' => ['latitude' => 30.0561, 'longitude' => 31.33], 'dropoff' => ['latitude' => 30.0276, 'longitude' => 31.2101]])->assertOk()->assertJsonCount(3, 'data.options')->json('data.options');
        $fare = collect($options)->firstWhere('vehicle_type', 'accessible_van')['fare'];

        $answer = $this->as($passenger, 'POST', 'trips', $this->tripData(['instructions' => 'I am at the gate']))->assertCreated();
        $answer->assertJsonPath('data.status', 'searching')->assertJsonPath('data.estimated_fare', $fare)->assertJsonCount(3, 'data.needs');
        $trip = Trip::find($answer->json('data.id'));
        $this->as($passenger, 'POST', 'trips', $this->tripData())->assertConflict()->assertJsonPath('error', 'already_on_trip');
        $this->as($this->person(), 'GET', "trips/{$trip->id}")->assertNotFound();

        $offer = $this->as($driver->user, 'GET', 'driver/offer')->assertOk()->assertJsonPath('data.match_percent', 100)->assertJsonPath('data.trip.needs.0.key', 'wheelchair_user')->json('data');
        $this->assertLessThanOrEqual(12, $offer['seconds_left']);
        $this->assertArrayNotHasKey('phone', $offer['trip']['passenger']);
        $this->as($this->readyDriver()->user, 'POST', "driver/offers/{$offer['id']}/accept")->assertNotFound();
        $this->as($driver->user, 'POST', "driver/offers/{$offer['id']}/accept")->assertOk()->assertJsonPath('data.status', 'accepted')->assertJsonPath('data.instructions', 'I am at the gate');
        $this->as($driver->user, 'POST', "driver/offers/{$offer['id']}/accept")->assertConflict();

        $this->as($passenger, 'GET', 'trips/current')->assertOk()->assertJsonPath('data.driver.name', $driver->user->name)->assertJsonPath('data.driver.phone', null)->assertJsonPath('data.vehicle.make_model', 'Toyota Hiace');
        $this->as($driver->user, 'GET', 'driver/trips/current')->assertOk()->assertJsonPath('data.id', $trip->id);
        $this->as($driver->user, 'POST', 'driver/location', ['latitude' => 30.058, 'longitude' => 31.332, 'speed_kmh' => 30, 'eta_minutes' => 2])->assertOk()->assertJsonPath('data.trip_id', $trip->id);
        $this->as($passenger, 'GET', "trips/{$trip->id}")->assertJsonPath('data.driver.location.latitude', 30.058);

        // The steps cannot be skipped.
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/complete")->assertConflict();
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/arrive")->assertOk();
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/board")->assertOk();
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/start")->assertConflict()->assertJsonPath('error', 'checks_missing');
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/checks", ['step' => 'help_offered'])->assertOk();
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/checks", ['step' => 'seat_belt'])->assertOk();
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/start")->assertOk();
        $this->as($passenger, 'POST', "trips/{$trip->id}/cancel")->assertConflict();
        $this->as($passenger, 'GET', "trips/{$trip->id}/receipt")->assertConflict();
        $this->travel(25)->minutes();
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/complete")->assertOk()->assertJsonPath('data.total_fare', $fare);
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/complete")->assertConflict();
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/cash-received")->assertOk()->assertJsonPath('data.payment_status', 'paid');

        $receipt = $this->as($passenger, 'GET', "trips/{$trip->id}/receipt")->assertOk()->json('data');
        $this->assertEquals($receipt['total_fare'], $receipt['base_fare'] + $receipt['distance_fare'] + $receipt['time_fare'] + $receipt['booking_fee']);

        // Cash stays with the driver: the wallet only loses the 15% fee.
        $fee = round($fare * 0.15, 2);
        $this->assertEquals(-$fee, (float) $driver->wallet->fresh()->balance);

        $this->as($passenger, 'POST', "trips/{$trip->id}/rating", ['stars' => 5, 'comment' => 'Very kind', 'tags' => ['helpful', 'safe']])->assertCreated();
        $this->as($passenger, 'POST', "trips/{$trip->id}/rating", ['stars' => 1])->assertConflict();
        $this->as($driver->user, 'POST', "trips/{$trip->id}/rating", ['stars' => 4, 'tags' => ['ready']])->assertCreated();
        $this->assertEquals(5, (float) $driver->fresh()->rating_average);
        $this->assertEquals(4, (float) $passenger->passengerProfile->fresh()->rating_average);

        $this->as($passenger, 'GET', 'trips?filter=completed')->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.my_rating', 5);
        $this->as($passenger, 'GET', 'me/places/recent')->assertOk()->assertJsonPath('data.0.name', 'Cairo University');
        $this->as($driver->user, 'GET', 'driver/trips?filter=completed')->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.driver_earnings', $fare - $fee);
        $this->assertArrayNotHasKey('driver_earnings', $this->as($passenger, 'GET', "trips/{$trip->id}")->json('data'));
        $this->as($passenger, 'GET', 'notifications?category=rides')->assertOk()->assertJsonPath('data.0.title', 'You have arrived');
    }

    public function test_card_payment_tip_and_failed_card(): void
    {
        $passenger = $this->person();
        $driver = $this->readyDriver();
        $card = $this->card($passenger);
        $trip = $this->accepted($passenger, $driver, ['payment_type' => 'card', 'payment_method_id' => $card]);
        $this->drive($trip, $driver);
        $fare = (float) $trip->fresh()->total_fare;
        $this->as($passenger, 'GET', "trips/{$trip->id}/receipt")->assertJsonPath('data.payment.status', 'paid')->assertJsonPath('data.payment.last_four', '4242');
        $net = $fare - round($fare * 0.15, 2);
        $this->assertEquals($net, (float) $driver->wallet->fresh()->balance);

        $this->as($passenger, 'POST', "trips/{$trip->id}/tip", ['amount' => 15, 'payment_method_id' => $card])->assertOk()->assertJsonPath('data.tip', 15);
        $this->as($passenger, 'POST', "trips/{$trip->id}/tip", ['amount' => 15, 'payment_method_id' => $card])->assertConflict();
        $this->assertEquals($net + 15, (float) $driver->wallet->fresh()->balance);

        // A declined card: the trip still ends and the driver is still paid.
        $driver->update(['located_at' => now()]);
        $bad = $this->card($passenger, 'tok_declined');
        $second = $this->accepted($passenger, $driver, ['payment_type' => 'card', 'payment_method_id' => $bad]);
        $this->drive($second, $driver);
        $this->as($passenger, 'GET', "trips/{$second->id}/receipt")->assertJsonPath('data.payment.status', 'failed');
        $this->as($passenger, 'POST', "trips/{$second->id}/pay", ['payment_method_id' => $bad])->assertStatus(402);
        $this->as($passenger, 'POST', "trips/{$second->id}/pay", ['payment_method_id' => $card])->assertOk()->assertJsonPath('data.payment.status', 'paid');
        $this->as($passenger, 'POST', "trips/{$second->id}/pay", ['payment_method_id' => $card])->assertConflict();

        // Staff sends part of the money back.
        $payment = $second->payments()->first();
        $this->as($this->staff('finance'), 'POST', "staff/payments/{$payment->id}/refund", ['amount' => 20, 'reason' => 'Late arrival'])->assertOk()->assertJsonPath('data.status', 'partly_refunded');
        $this->as($this->staff('finance'), 'POST', "staff/payments/{$payment->id}/refund", ['amount' => $fare, 'reason' => 'Too much'])->assertConflict();
        $this->as($this->staff('support'), 'POST', "staff/payments/{$payment->id}/refund", ['amount' => 1, 'reason' => 'x'])->assertForbidden();
    }

    public function test_only_suitable_drivers_are_asked(): void
    {
        $passenger = $this->person([], ['wheelchair_user', 'ramp']);
        $broken = $this->readyDriver();
        $this->as($broken->user, 'PATCH', "driver/vehicles/{$broken->activeVehicle->id}/features/ramp", ['is_enabled' => false])->assertOk();
        $noCash = $this->readyDriver();
        $noCash->settings->update(['accepts_cash' => false]);
        $far = $this->readyDriver(['latitude' => 30.30, 'longitude' => 31.60]);
        $offline = $this->readyDriver(['is_online' => false]);
        $silent = $this->readyDriver(['located_at' => now()->subHour()]);
        $this->readyDriver([], 'standard');

        $id = $this->as($passenger, 'POST', 'trips', $this->tripData())->assertCreated()->json('data.id');
        $this->assertSame(0, Trip::find($id)->offers()->count());

        $good = $this->readyDriver();
        $this->as($passenger, 'GET', "trips/{$id}")->assertJsonPath('data.status', 'searching');
        $this->assertSame([$good->id], Trip::find($id)->offers()->pluck('driver_id')->all());

        // A normal car cannot be booked for a wheelchair.
        $this->as($this->person([], ['ramp']), 'POST', 'trips', $this->tripData(['vehicle_type' => 'standard']))->assertStatus(422)->assertJsonPath('error', 'needs_accessible_vehicle');
    }

    public function test_the_next_driver_is_asked_and_the_search_ends(): void
    {
        $passenger = $this->person();
        $near = $this->readyDriver();
        $next = $this->readyDriver(['latitude' => 30.0700, 'longitude' => 31.3400]);
        $third = $this->readyDriver(['latitude' => 30.0750, 'longitude' => 31.3450]);
        $trip = Trip::find($this->as($passenger, 'POST', 'trips', $this->tripData())->json('data.id'));

        $offer = $this->as($near->user, 'GET', 'driver/offer')->json('data.id');
        $this->as($next->user, 'GET', 'driver/offer')->assertJsonPath('data', null);
        $this->as($near->user, 'POST', "driver/offers/{$offer}/decline", ['reason' => 'too_far'])->assertOk();
        $late = $this->as($next->user, 'GET', 'driver/offer')->json('data.id');
        $this->assertNotNull($late);

        // No answer in 12 seconds: the third driver is asked.
        $this->travel(13)->seconds();
        $this->as($passenger, 'GET', "trips/{$trip->id}")->assertOk();
        $this->as($next->user, 'POST', "driver/offers/{$late}/accept")->assertConflict()->assertJsonPath('error', 'offer_gone');
        $this->assertNotNull($this->as($third->user, 'GET', 'driver/offer')->json('data.id'));

        $this->travel(6)->minutes();
        $this->as($passenger, 'GET', "trips/{$trip->id}")->assertJsonPath('data.status', 'no_driver');
        $this->as($passenger, 'GET', 'trips?filter=cancelled')->assertJsonCount(1, 'data');
    }

    public function test_driver_cancels_and_a_broken_ramp_stops_ramp_requests(): void
    {
        $passenger = $this->person([], ['ramp']);
        $first = $this->readyDriver();
        $second = $this->readyDriver(['latitude' => 30.0700, 'longitude' => 31.3400]);
        $trip = $this->accepted($passenger, $first);
        $this->as($first->user, 'POST', "driver/trips/{$trip->id}/cancel", ['reason' => 'ramp', 'note' => 'Stuck'])->assertOk();

        $this->assertFalse($first->fresh()->is_online);
        $this->assertFalse((bool) $first->activeVehicle->features()->where('key', 'ramp')->first()->pivot->is_enabled);
        $this->assertSame('searching', $trip->fresh()->status->value);
        $this->assertNull($trip->fresh()->driver_id);
        $offer = $this->as($second->user, 'GET', 'driver/offer')->json('data.id');
        $this->as($second->user, 'POST', "driver/offers/{$offer}/accept")->assertOk();
        $this->as($first->user, 'POST', "driver/trips/{$trip->id}/arrive")->assertNotFound();
    }

    public function test_passenger_cancels_and_no_show(): void
    {
        $passenger = $this->person();
        $driver = $this->readyDriver();
        $trip = $this->accepted($passenger, $driver);
        $this->as($passenger, 'POST', "trips/{$trip->id}/cancel", ['reason' => 'changed_plans'])->assertOk()->assertJsonPath('data.cancelled_by', 'passenger');

        $trip = $this->accepted($passenger, $driver);
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/arrive")->assertOk();
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/cancel", ['reason' => 'no_show'])->assertConflict()->assertJsonPath('error', 'too_early');
        $this->travel(11)->minutes();
        $this->as($driver->user, 'POST', "driver/trips/{$trip->id}/cancel", ['reason' => 'no_show'])->assertOk();
        $this->assertTrue($trip->fresh()->is_no_show);
        $this->assertEquals(20, (float) $driver->wallet->fresh()->balance);
    }

    public function test_booked_trip_from_claim_to_start(): void
    {
        $passenger = $this->person();
        $driver = $this->readyDriver();
        $this->as($passenger, 'POST', 'trips', $this->tripData(['scheduled_at' => now()->addMinutes(5)->toIso8601String()]))->assertStatus(422);
        $at = now()->addDay();
        $trip = Trip::find($this->as($passenger, 'POST', 'trips', $this->tripData(['scheduled_at' => $at->toIso8601String()]))->assertCreated()->assertJsonPath('data.status', 'scheduled')->json('data.id'));

        $this->as($driver->user, 'GET', 'driver/booked')->assertOk()->assertJsonCount(1, 'data');
        $this->as($driver->user, 'POST', "driver/booked/{$trip->id}/claim")->assertOk();
        $this->as($this->readyDriver()->user, 'POST', "driver/booked/{$trip->id}/claim")->assertConflict();
        $this->as($driver->user, 'PUT', "driver/booked/{$trip->id}/reminder", ['minutes_before' => 60])->assertOk();
        $this->as($driver->user, 'GET', 'driver/trips?filter=booked')->assertJsonCount(1, 'data');

        // A claimed trip tomorrow does not stop the driver from working today.
        $today = $this->accepted($this->person(), $driver);
        $this->drive($today, $driver);

        $this->travelTo($at->copy()->subMinutes(59));
        $this->artisan('maak:minute')->assertSuccessful();
        $this->as($driver->user, 'GET', 'notifications')->assertJsonPath('data.0.title', 'Booked ride soon');
        $this->travelTo($at->copy()->subMinutes(29));
        $this->artisan('maak:minute')->assertSuccessful();
        $this->assertSame('accepted', $trip->fresh()->status->value);

        // Given back: another driver is searched for.
        $later = now()->addDays(2);
        $second = Trip::find($this->as($this->person(), 'POST', 'trips', $this->tripData(['scheduled_at' => $later->toIso8601String()]))->json('data.id'));
        $other = $this->readyDriver();
        $this->as($other->user, 'POST', "driver/booked/{$second->id}/claim")->assertOk();
        $this->as($other->user, 'POST', "driver/booked/{$second->id}/release")->assertOk();
        $this->travelTo($later->copy()->subMinutes(20));
        $other->update(['located_at' => now(), 'is_online' => true]);
        $this->artisan('maak:minute')->assertSuccessful();
        $this->assertSame('searching', $second->fresh()->status->value);
        $this->assertNotNull($this->as($other->user, 'GET', 'driver/offer')->json('data.id'));
    }

    public function test_caregiver_books_and_follows(): void
    {
        $passenger = $this->person([], ['ramp']);
        $caregiver = $this->person();
        $this->as($caregiver, 'POST', 'trips', $this->tripData(['passenger_id' => $passenger->id]))->assertForbidden();
        $link = $this->as($passenger, 'POST', 'me/caregivers', ['phone' => $caregiver->phone, 'can_book' => true, 'can_view_contacts' => true])->assertCreated()->json('data.id');
        $this->as($caregiver, 'POST', 'trips', $this->tripData(['passenger_id' => $passenger->id]))->assertForbidden();
        $this->as($caregiver, 'PATCH', "me/caregivers/{$link}", ['accept' => true, 'can_view_trips' => true])->assertOk()->assertJsonPath('data.status', 'active')->assertJsonPath('data.can_view_trips', false);
        $this->as($caregiver, 'GET', 'me/caregivers')->assertOk()->assertJsonPath('data.0.my_role', 'caregiver');
        $this->as($caregiver, 'GET', "passengers/{$passenger->id}/accessibility")->assertOk()->assertJsonPath('data.needs.0', 'ramp');
        $this->as($caregiver, 'PUT', "passengers/{$passenger->id}/accessibility", ['needs' => []])->assertForbidden();
        $this->as($caregiver, 'GET', "passengers/{$passenger->id}/contacts")->assertOk();
        $this->as($caregiver, 'GET', "trips?passenger_id={$passenger->id}")->assertForbidden();

        $driver = $this->readyDriver();
        $answer = $this->as($caregiver, 'POST', 'trips', $this->tripData(['passenger_id' => $passenger->id]))->assertCreated()->assertJsonPath('data.booked_by.id', $caregiver->id);
        $this->as($passenger, 'PATCH', "me/caregivers/{$link}", ['can_view_trips' => true])->assertOk();
        $this->as($caregiver, 'GET', "trips?passenger_id={$passenger->id}")->assertOk()->assertJsonCount(1, 'data');
        $this->as($passenger, 'PATCH', "me/caregivers/{$link}", ['can_edit_preferences' => true])->assertOk();
        $this->as($caregiver, 'PUT', "passengers/{$passenger->id}/accessibility", ['needs' => ['ramp', 'visual']])->assertOk()->assertJsonCount(2, 'data.needs');
        $this->as($passenger, 'DELETE', "me/caregivers/{$link}")->assertOk();
        $this->as($caregiver, 'GET', "passengers/{$passenger->id}/accessibility")->assertForbidden();
    }

    public function test_sharing_and_chat(): void
    {
        $passenger = $this->person();
        $contact = $this->as($passenger, 'POST', 'me/contacts', ['name' => 'Sara', 'phone' => '01066666666', 'relationship' => 'Sister', 'is_primary' => true])->assertCreated()->json('data.id');
        $driver = $this->readyDriver();
        $trip = $this->accepted($passenger, $driver);

        $share = $this->as($passenger, 'POST', "trips/{$trip->id}/shares", ['contact_ids' => [$contact], 'minutes' => 60])->assertCreated()->json('data');
        $this->assertSame('+201066666666', end($this->sms)[0]);
        $token = basename($share['url']);
        $seen = $this->as(null, 'GET', "shared/{$token}")->assertOk()->assertJsonPath('data.vehicle.make_model', 'Toyota Hiace')->json('data');
        $this->assertStringNotContainsString($passenger->phone, json_encode($seen));
        $this->as($passenger, 'DELETE', "trips/{$trip->id}/shares/{$share['id']}")->assertOk();
        $this->as(null, 'GET', "shared/{$token}")->assertNotFound();

        $first = $this->as($passenger, 'POST', "trips/{$trip->id}/messages", ['body' => 'I am at the gate'])->assertCreated()->json('data.id');
        $this->as($driver->user, 'GET', "trips/{$trip->id}/messages")->assertOk()->assertJsonPath('data.0.is_mine', false);
        $this->as($driver->user, 'POST', "trips/{$trip->id}/messages", ['file' => UploadedFile::fake()->create('voice.mp3', 50, 'audio/mpeg')])->assertCreated()->assertJsonPath('data.type', 'voice');
        $file = $this->as($passenger, 'GET', "trips/{$trip->id}/messages?after={$first}")->assertJsonCount(1, 'data')->json('data.0.attachments.0.id');
        $this->as($passenger, 'GET', "files/attachments/{$file}")->assertOk();
        $this->as($this->person(), 'GET', "files/attachments/{$file}")->assertNotFound();
        $this->as($this->person(), 'GET', "trips/{$trip->id}/messages")->assertNotFound();
        $this->as($passenger, 'POST', "trips/{$trip->id}/messages", ['file' => UploadedFile::fake()->create('virus.exe', 5)])->assertStatus(422);
        $this->as($passenger, 'POST', "trips/{$trip->id}/cancel")->assertOk();
        $this->as($passenger, 'POST', "trips/{$trip->id}/messages", ['body' => 'Hello?'])->assertConflict();

        $this->as($passenger, 'GET', 'notifications')->assertOk()->assertJsonPath('meta.unread', 2);
        $id = $passenger->notifications()->first()->id;
        $this->as($passenger, 'POST', "notifications/{$id}/read")->assertOk();
        $this->as($passenger, 'POST', 'notifications/read')->assertOk();
        $this->as($passenger, 'GET', 'notifications')->assertJsonPath('meta.unread', 0);
    }

    public function test_places_contacts_and_payment_methods(): void
    {
        $user = $this->person();
        $other = $this->person();
        $home = ['type' => 'home', 'name' => 'Home', 'address' => 'Nasr City', 'latitude' => 30.05, 'longitude' => 31.33];
        $id = $this->as($user, 'POST', 'me/places', $home)->assertCreated()->json('data.id');
        $this->as($user, 'POST', 'me/places', ['name' => 'New home'] + $home)->assertCreated()->assertJsonPath('data.id', $id);
        $this->as($user, 'PATCH', "me/places/{$id}", ['name' => 'My home'])->assertOk()->assertJsonPath('data.name', 'My home');
        $this->as($other, 'PATCH', "me/places/{$id}", ['name' => 'Mine'])->assertNotFound();
        $this->as($user, 'GET', 'me/places')->assertJsonCount(1, 'data');
        $this->as($user, 'DELETE', "me/places/{$id}")->assertOk();

        $contact = $this->as($user, 'POST', 'me/contacts', ['name' => 'Sara', 'phone' => '01066666666'])->assertCreated()->json('data.id');
        $this->as($user, 'POST', 'me/contacts', ['name' => 'Sara again', 'phone' => '+201066666666'])->assertStatus(422);
        $this->as($user, 'PATCH', "me/contacts/{$contact}", ['notify_on_sos' => false])->assertOk()->assertJsonPath('data.notify_on_sos', false);
        $this->as($user, 'GET', 'me/contacts')->assertJsonCount(1, 'data');
        $this->as($other, 'DELETE', "me/contacts/{$contact}")->assertNotFound();
        $this->as($user, 'DELETE', "me/contacts/{$contact}")->assertOk();

        $this->as($user, 'POST', 'me/payment-methods', ['type' => 'card', 'token' => '4242 4242 4242 4242'])->assertStatus(422);
        $first = $this->card($user);
        $second = $this->as($user, 'POST', 'me/payment-methods', ['type' => 'wallet', 'token' => 'tok_wallet'])->assertCreated()->assertJsonPath('data.is_default', false)->json('data.id');
        foreach ([1, 2] as $time) { // Choosing the default again keeps it.
            $this->as($user, 'PUT', "me/payment-methods/{$second}/default")->assertOk()->assertJsonPath('data.0.id', $second)->assertJsonPath('data.0.is_default', true);
        }
        $this->as($other, 'POST', 'trips', $this->tripData(['payment_type' => 'card', 'payment_method_id' => $first]))->assertStatus(422)->assertJsonPath('error', 'payment_method_missing');
        $this->as($user, 'DELETE', "me/payment-methods/{$first}")->assertOk();
        $this->as($user, 'GET', 'me/payment-methods')->assertJsonCount(1, 'data')->assertJsonMissingPath('data.0.gateway_token');
        config(['maak.fake_payments' => false]);
        $this->as($user, 'POST', 'me/payment-methods', ['type' => 'card', 'token' => 'tok_ok'])->assertStatus(503);

        $this->as($user, 'PUT', 'me/accessibility', ['needs' => ['wheelchair_user', 'ramp'], 'notes' => 'Folding wheelchair'])->assertOk();
        $this->as($user, 'GET', 'me/accessibility')->assertOk()->assertJsonPath('data.notes', 'Folding wheelchair');
        $this->as($user, 'PUT', 'me/accessibility', ['needs' => ['nonsense']])->assertStatus(422);
    }
}
