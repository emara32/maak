<?php

namespace Database\Seeders;

use App\Enums\DocumentType;
use App\Enums\DriverStatus;
use App\Enums\OfferStatus;
use App\Enums\PaymentStatus;
use App\Enums\PaymentType;
use App\Enums\PayoutStatus;
use App\Enums\ReviewStatus;
use App\Enums\TicketKind;
use App\Enums\TripCheckStep;
use App\Enums\TripStatus;
use App\Enums\WalletTransactionType;
use App\Models\AccessibilityOption;
use App\Models\Bank;
use App\Models\CancellationReason;
use App\Models\CaregiverLink;
use App\Models\Conversation;
use App\Models\Driver;
use App\Models\Payment;
use App\Models\Payout;
use App\Models\Rating;
use App\Models\RatingTag;
use App\Models\ServiceArea;
use App\Models\SupportTicket;
use App\Models\TicketCategory;
use App\Models\Trip;
use App\Models\User;
use App\Models\VehicleFeature;
use App\Models\VehicleType;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use RuntimeException;

/**
 * Invented people and trips, like the ones on the app screens.
 * Every account signs in with the password "password". Never run it on a live server.
 */
class DemoSeeder extends Seeder
{
    private const PLACES = [
        'Nasr City' => ['12 El Nasr Street, Nasr City, Cairo', 30.0561, 31.3300],
        'Cairo University' => ['Al Orman, main gate, Giza', 30.0276, 31.2101],
        'Heliopolis Club' => ['Heliopolis, Cairo', 30.0890, 31.3190],
        'City Stars Mall' => ['Nasr City, Cairo', 30.0729, 31.3460],
        'Al Salam Hospital' => ['Heliopolis, Cairo', 30.0850, 31.3400],
    ];

    public function run(): void
    {
        if (app()->isProduction()) {
            throw new RuntimeException('DemoSeeder is only for development.');
        }
        if (User::where('email', 'admin@example.com')->exists()) {
            return;
        }

        DB::transaction(function () {
            $this->user('Admin', 'admin@example.com', '+201000000001', ['staff_role' => 'admin']);

            $ahmed = $this->passenger('Ahmed Mohamed', 'ahmed@example.com', '+201000000002', ['wheelchair_user', 'ramp', 'help_pickup', 'written']);
            $mariam = $this->passenger('Mariam Adel', 'mariam@example.com', '+201000000003', ['wheelchair_user', 'hearing', 'ramp', 'written'], 'I use a folding wheelchair.');
            $youssef = $this->passenger('Youssef Samir', 'youssef@example.com', '+201000000004', ['visual', 'help_dropoff']);
            $sara = $this->user('Sara Mohamed', 'sara@example.com', '+201000000005');

            $ahmed->savedPlaces()->createMany([
                $this->place('Nasr City') + ['type' => 'home', 'name' => 'Home'],
                $this->place('Cairo University') + ['type' => 'favorite', 'name' => 'Cairo University'],
            ]);
            $ahmed->trustedContacts()->createMany([
                ['name' => 'Sara Mohamed', 'phone' => '+201000000005', 'relationship' => 'Sister', 'is_primary' => true],
                ['name' => 'Mohamed Ali', 'phone' => '+201000000006', 'relationship' => 'Friend'],
            ]);
            CaregiverLink::create([
                'passenger_id' => $ahmed->id, 'caregiver_id' => $sara->id, 'status' => 'active',
                'can_book' => true, 'can_track' => true, 'can_view_contacts' => true, 'accepted_at' => now(),
            ]);

            $driver = $this->driver();

            $this->completedTrip($driver, $mariam, 'Nasr City', 'Cairo University', now()->subDays(3)->setTime(10, 10), PaymentType::Cash, 5);
            $this->completedTrip($driver, $ahmed, 'Nasr City', 'Heliopolis Club', now()->subDays(2)->setTime(8, 50), PaymentType::Wallet, 5, '15');
            $this->completedTrip($driver, $youssef, 'City Stars Mall', 'Nasr City', now()->subDay()->setTime(16, 20), PaymentType::Card, 4);

            $this->cancelledTrip($driver, $youssef);
            $this->activeTrip($driver, $mariam);

            Trip::create($this->route('Heliopolis Club', 'Al Salam Hospital') + [
                'passenger_id' => $ahmed->id, 'booked_by_id' => $sara->id,
                'vehicle_type_id' => VehicleType::firstWhere('key', 'accessible_van')->id,
                'status' => TripStatus::Scheduled, 'scheduled_at' => now()->addDay()->setTime(9, 0),
            ])->accessibilityOptions()->sync($ahmed->passengerProfile->accessibilityOptions->pluck('id'));

            $this->payout($driver);

            SupportTicket::create([
                'user_id' => $driver->user_id, 'kind' => TicketKind::Problem,
                'ticket_category_id' => TicketCategory::firstWhere(['kind' => 'problem', 'key' => 'payment'])->id,
                'description' => 'When will my payout arrive?', 'contact_method' => 'app',
            ]);
        });
    }

    private function user(string $name, string $email, string $phone, array $more = []): User
    {
        $user = User::create($more + [
            'name' => $name, 'email' => $email, 'phone' => $phone, 'password' => 'password',
            'email_verified_at' => now(), 'phone_verified_at' => now(),
        ]);
        $user->settings()->create(['locale' => 'ar']);

        return $user;
    }

    private function passenger(string $name, string $email, string $phone, array $needs, ?string $notes = null): User
    {
        $user = $this->user($name, $email, $phone);
        $user->passengerProfile()->create(['accessibility_notes' => $notes])
            ->accessibilityOptions()->sync(AccessibilityOption::whereIn('key', $needs)->pluck('id'));

        return $user;
    }

    private function driver(): Driver
    {
        $user = $this->user('Khaled Hassan', 'driver@example.com', '+201000000010');
        $driver = Driver::create([
            'user_id' => $user->id, 'status' => DriverStatus::Approved, 'approved_at' => now()->subYears(2),
            'national_id' => '00000000000000', 'bio' => 'Two years driving accessible vans.',
            'training_completed_at' => now()->subMonths(2), 'training_expires_on' => today()->addMonths(10),
            'is_online' => true, 'latitude' => 30.0600, 'longitude' => 31.3350, 'located_at' => now(),
        ]);
        $driver->settings()->create(['daily_goal' => 600]);
        $driver->wallet()->create();
        $driver->languages()->createMany([['language' => 'arabic'], ['language' => 'english']]);
        $driver->serviceAreas()->sync(ServiceArea::whereIn('name_en', ['Nasr City', 'Heliopolis'])->pluck('id'));
        $driver->shifts()->create(['started_at' => now()->subHours(3)]);
        foreach (range(0, 6) as $day) {
            $driver->workingHours()->create(['weekday' => $day, 'starts_at' => '06:00', 'ends_at' => $day === 5 ? '11:00' : '14:00']);
        }

        $vehicle = $driver->vehicles()->create([
            'vehicle_type_id' => VehicleType::firstWhere('key', 'accessible_van')->id,
            'make_model' => 'Toyota Hiace', 'model_year' => 2024, 'color' => 'White', 'plate_number' => 'ABC 1234',
            'status' => ReviewStatus::Approved, 'is_active' => true, 'odometer_km' => 48200, 'wheelchair_places' => 1,
            'accepts_manual_wheelchair' => true, 'accepts_folding_wheelchair' => true,
            'wheelchair_entry' => 'rear', 'ramp_width_cm' => 80, 'ramp_max_weight_kg' => 250,
        ]);
        foreach (VehicleFeature::where('key', '!=', 'lift')->get() as $feature) {
            $vehicle->features()->attach($feature, [
                'status' => ReviewStatus::Approved,
                'approved_until' => $feature->needs_inspection ? today()->addMonths(10) : null,
            ]);
        }
        foreach (['front', 'side', 'interior', 'ramp'] as $position) {
            $vehicle->photos()->create(['position' => $position, 'path' => "demo/vehicle-{$position}.jpg", 'status' => ReviewStatus::Approved]);
        }
        $vehicle->services()->create(['kind' => 'oil_change', 'due_at_km' => 49000]);

        $ofVehicle = [DocumentType::VehicleRegistration, DocumentType::RampInspection, DocumentType::Insurance];
        foreach (DocumentType::cases() as $type) {
            $driver->documents()->create([
                'type' => $type, 'vehicle_id' => in_array($type, $ofVehicle, true) ? $vehicle->id : null,
                'front_path' => "demo/{$type->value}.pdf", 'status' => ReviewStatus::Approved, 'reviewed_at' => now()->subMonth(),
                'expires_on' => $type === DocumentType::ProfilePhoto ? null : today()->addMonths(8),
            ]);
        }

        return $driver->setRelation('activeVehicle', $vehicle);
    }

    private function place(string $name): array
    {
        [$address, $latitude, $longitude] = self::PLACES[$name];

        return compact('name', 'address', 'latitude', 'longitude');
    }

    private function route(string $from, string $to, int $km = 12, int $minutes = 25): array
    {
        $a = $this->place($from);
        $b = $this->place($to);

        return [
            'pickup_name' => $a['name'], 'pickup_address' => $a['address'], 'pickup_latitude' => $a['latitude'], 'pickup_longitude' => $a['longitude'],
            'dropoff_name' => $b['name'], 'dropoff_address' => $b['address'], 'dropoff_latitude' => $b['latitude'], 'dropoff_longitude' => $b['longitude'],
            'estimated_km' => $km, 'estimated_minutes' => $minutes, 'estimated_fare' => 120,
        ];
    }

    private function trip(Driver $driver, User $passenger, string $from, string $to, Carbon $at, array $more): Trip
    {
        $trip = Trip::create($more + $this->route($from, $to) + [
            'passenger_id' => $passenger->id, 'booked_by_id' => $passenger->id, 'driver_id' => $driver->id,
            'vehicle_id' => $driver->activeVehicle->id, 'vehicle_type_id' => $driver->activeVehicle->vehicle_type_id,
            'accepted_at' => $at->copy()->subMinutes(12), 'created_at' => $at->copy()->subMinutes(15),
        ]);
        $trip->accessibilityOptions()->sync($passenger->passengerProfile->accessibilityOptions->pluck('id'));
        $trip->offers()->create([
            'driver_id' => $driver->id, 'status' => OfferStatus::Accepted, 'match_percent' => 100, 'pickup_km' => 1.2,
            'pickup_minutes' => 4, 'expires_at' => $at->copy()->subMinutes(12), 'answered_at' => $at->copy()->subMinutes(12),
        ]);

        return $trip;
    }

    private function completedTrip(Driver $driver, User $passenger, string $from, string $to, Carbon $at, PaymentType $type, int $stars, string $tip = '0'): void
    {
        // 75 base + 12 km x 2.50 + 15 booking = 120. The fee is 15% = 18.
        $trip = $this->trip($driver, $passenger, $from, $to, $at, [
            'status' => TripStatus::Completed, 'payment_type' => $type, 'actual_km' => 12, 'actual_minutes' => 25,
            'base_fare' => 75, 'distance_fare' => 30, 'time_fare' => 0, 'booking_fee' => 15, 'total_fare' => 120, 'tip' => $tip,
            'service_fee_rate' => 15, 'service_fee' => 18, 'driver_earnings' => 102 + (int) $tip,
            'arrived_at' => $at->copy()->subMinutes(5), 'started_at' => $at, 'completed_at' => $at->copy()->addMinutes(25),
        ]);
        foreach (TripCheckStep::cases() as $step) {
            $trip->checks()->create(['step' => $step, 'checked_at' => $at]);
        }
        foreach ([TripStatus::Accepted, TripStatus::Arrived, TripStatus::Boarding, TripStatus::InProgress, TripStatus::Completed] as $status) {
            $trip->events()->create(['status' => $status, 'user_id' => $driver->user_id, 'created_at' => $at]);
        }

        Payment::create([
            'trip_id' => $trip->id, 'user_id' => $passenger->id, 'type' => $type, 'amount' => 120 + (int) $tip,
            'status' => PaymentStatus::Paid, 'paid_at' => $trip->completed_at,
        ]);

        // Cash stays with the driver, so only the fee goes through the wallet.
        if ($type !== PaymentType::Cash) {
            $driver->wallet->add(WalletTransactionType::TripFare, '120', $trip);
            if ($tip !== '0') {
                $driver->wallet->add(WalletTransactionType::Tip, $tip, $trip);
            }
        }
        $driver->wallet->add(WalletTransactionType::ServiceFee, '-18', $trip);

        $rating = Rating::create([
            'trip_id' => $trip->id, 'rater_id' => $passenger->id, 'rated_id' => $driver->user_id, 'about' => 'driver',
            'stars' => $stars, 'comment' => 'He had the ramp ready before I came out.',
        ]);
        $rating->tags()->sync(RatingTag::where('about', 'driver')->whereIn('key', ['helpful', 'safe'])->pluck('id'));

        $received = Rating::where(['rated_id' => $driver->user_id, 'about' => 'driver']);
        $driver->forceFill([
            'rating_average' => round((float) $received->avg('stars'), 2),
            'rating_count' => $received->count(),
            'trips_count' => $driver->trips()->where('status', TripStatus::Completed)->count(),
        ])->save();
        $passenger->passengerProfile->increment('trips_count');
    }

    private function cancelledTrip(Driver $driver, User $passenger): void
    {
        $at = now()->subDays(5)->setTime(16, 10);
        $this->trip($driver, $passenger, 'Nasr City', 'City Stars Mall', $at, [
            'status' => TripStatus::Cancelled, 'cancelled_at' => $at, 'cancelled_by' => 'passenger',
            'cancellation_reason_id' => CancellationReason::firstWhere(['audience' => 'passenger_cancel', 'key' => 'changed_plans'])->id,
        ]);
    }

    private function activeTrip(Driver $driver, User $passenger): void
    {
        $trip = $this->trip($driver, $passenger, 'Nasr City', 'Cairo University', now()->subMinutes(10), [
            'status' => TripStatus::InProgress, 'started_at' => now()->subMinutes(10), 'eta_at' => now()->addMinutes(15),
            'instructions' => 'Please park close to the entrance.',
        ]);
        $trip->locations()->create(['latitude' => 30.0480, 'longitude' => 31.2900, 'speed_kmh' => 40, 'recorded_at' => now()]);

        $chat = Conversation::create(['trip_id' => $trip->id, 'last_message_at' => now()]);
        $chat->messages()->createMany([
            ['sender_id' => $passenger->id, 'body' => 'Hello, I will wait at the building entrance.', 'read_at' => now()],
            ['sender_id' => $driver->user_id, 'body' => 'The ramp and straps are ready for you.'],
        ]);
    }

    private function payout(Driver $driver): void
    {
        $account = $driver->payoutAccounts()->create([
            'type' => 'bank', 'bank_id' => Bank::firstWhere('name_en', 'Bank Misr')->id, 'account_name' => 'Khaled Hassan',
            'account_number' => 'EG000000000000000000000004821', 'last_four' => '4821',
            'status' => ReviewStatus::Approved, 'is_main' => true, 'verified_at' => now(),
        ]);
        $payout = Payout::create([
            'driver_id' => $driver->id, 'payout_account_id' => $account->id, 'kind' => 'withdrawal',
            'amount' => 100, 'status' => PayoutStatus::Processing, 'expected_on' => today()->addDays(2), 'processing_at' => now(),
        ]);
        $driver->wallet->add(WalletTransactionType::Payout, '-100', null, $payout);
    }
}
