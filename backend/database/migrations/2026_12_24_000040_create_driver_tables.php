<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Drivers, vehicles, documents and working settings.
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('drivers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->restrictOnDelete();
            $table->string('number', 20)->unique()->comment('DRV-20418');
            $table->string('status', 20)->default('draft')->index()->comment('DriverStatus');
            $table->string('status_reason')->nullable()->comment('Shown when rejected or on hold');
            $table->timestamp('submitted_at')->nullable();
            $table->timestamp('approved_at')->nullable();
            $table->timestamp('on_hold_since')->nullable();
            $table->text('national_id')->nullable()->comment('Encrypted');
            $table->char('national_id_hash', 64)->nullable()->unique()->comment('HMAC, to stop two accounts with one ID');
            $table->string('bio', 500)->nullable();
            $table->timestamp('training_completed_at')->nullable();
            $table->date('training_expires_on')->nullable();
            $table->boolean('is_online')->default(false);
            $table->decimal('latitude', 10, 7)->nullable()->comment('Last position while online');
            $table->decimal('longitude', 10, 7)->nullable();
            $table->timestamp('located_at')->nullable();
            $table->decimal('rating_average', 3, 2)->nullable();
            $table->unsignedInteger('rating_count')->default(0);
            $table->unsignedInteger('trips_count')->default(0);
            $table->decimal('acceptance_rate', 5, 2)->nullable();
            $table->timestamps();
            $table->softDeletes();
            $table->index(['is_online', 'latitude', 'longitude']);
        });

        Schema::create('driver_languages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('driver_id')->constrained()->cascadeOnDelete();
            $table->string('language', 20)->comment('arabic, english or sign_language');
            $table->unique(['driver_id', 'language']);
        });

        Schema::create('vehicles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('driver_id')->constrained()->restrictOnDelete();
            $table->foreignId('vehicle_type_id')->constrained()->restrictOnDelete();
            $table->string('make_model')->comment('Toyota Hiace');
            $table->unsignedSmallInteger('model_year');
            $table->string('color', 30);
            $table->string('plate_number', 20)->unique();
            $table->unsignedTinyInteger('passenger_seats')->default(4);
            $table->string('status', 20)->default('pending')->index()->comment('ReviewStatus');
            $table->boolean('is_active')->default(false)->comment('The vehicle the driver uses now');
            $table->unsignedInteger('odometer_km')->nullable();
            // Wheelchair setup
            $table->unsignedTinyInteger('wheelchair_places')->default(0);
            $table->boolean('accepts_manual_wheelchair')->default(false);
            $table->boolean('accepts_folding_wheelchair')->default(false);
            $table->boolean('accepts_electric_wheelchair')->default(false);
            $table->string('wheelchair_entry', 10)->nullable()->comment('rear or side');
            $table->unsignedSmallInteger('ramp_width_cm')->nullable();
            $table->unsignedSmallInteger('ramp_max_weight_kg')->nullable();
            $table->timestamps();
            $table->softDeletes();
            $table->index(['driver_id', 'is_active']);
        });

        Schema::create('vehicle_vehicle_feature', function (Blueprint $table) {
            $table->foreignId('vehicle_id')->constrained()->cascadeOnDelete();
            $table->foreignId('vehicle_feature_id')->constrained()->cascadeOnDelete();
            $table->boolean('is_enabled')->default(true)->comment('The driver turns it off when it stops working');
            $table->string('status', 20)->default('pending')->comment('ReviewStatus');
            $table->date('approved_until')->nullable();
            $table->timestamps();
            $table->primary(['vehicle_id', 'vehicle_feature_id']);
        });

        Schema::create('vehicle_photos', function (Blueprint $table) {
            $table->id();
            $table->foreignId('vehicle_id')->constrained()->cascadeOnDelete();
            $table->string('position', 10)->comment('front, side, interior or ramp');
            $table->string('path');
            $table->string('status', 20)->default('pending')->comment('ReviewStatus');
            $table->timestamps();
            $table->index(['vehicle_id', 'position']);
        });

        // Each upload is a new row, so the review history is kept. The newest row of a type counts.
        Schema::create('documents', function (Blueprint $table) {
            $table->id();
            $table->foreignId('driver_id')->constrained()->cascadeOnDelete();
            $table->foreignId('vehicle_id')->nullable()->constrained()->cascadeOnDelete()->comment('For registration, ramp and insurance');
            $table->string('type', 30)->comment('DocumentType');
            $table->string('front_path')->comment('Private disk, never public');
            $table->string('back_path')->nullable();
            $table->date('issued_on')->nullable();
            $table->date('expires_on')->nullable()->index();
            $table->string('status', 20)->default('pending')->index()->comment('ReviewStatus');
            $table->string('rejection_reason')->nullable();
            $table->foreignId('reviewed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamps();
            $table->index(['driver_id', 'type']);
        });

        Schema::create('vehicle_services', function (Blueprint $table) {
            $table->id();
            $table->foreignId('vehicle_id')->constrained()->cascadeOnDelete();
            $table->string('kind', 30)->comment('oil_change, tire_check, brake_check or other');
            $table->string('note')->nullable();
            $table->unsignedInteger('due_at_km')->nullable();
            $table->date('due_on')->nullable();
            $table->unsignedInteger('done_at_km')->nullable();
            $table->date('done_on')->nullable()->comment('Empty = still coming up');
            $table->timestamps();
            $table->index(['vehicle_id', 'done_on']);
        });

        Schema::create('driver_settings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('driver_id')->unique()->constrained()->cascadeOnDelete();
            // Trips I want
            $table->unsignedTinyInteger('max_pickup_km')->default(5);
            $table->boolean('short_trips')->default(true);
            $table->boolean('long_trips')->default(true);
            $table->boolean('booked_trips')->default(true);
            $table->boolean('airport_trips')->default(true);
            $table->boolean('auto_accept')->default(false);
            $table->boolean('next_trip_early')->default(true);
            $table->boolean('head_home')->default(false);
            // Payments and payouts
            $table->boolean('accepts_cash')->default(true);
            $table->boolean('accepts_card')->default(true);
            $table->boolean('accepts_wallet')->default(true);
            $table->string('payout_frequency', 10)->default('weekly')->comment('daily, weekly or off');
            $table->boolean('weekly_report_email')->default(true);
            $table->boolean('show_fee_on_trips')->default(true);
            $table->decimal('daily_goal', 10, 2)->nullable();
            // Hours and reminders
            $table->boolean('remind_to_rest')->default(true);
            $table->boolean('offline_when_hours_end')->default(false);
            $table->boolean('remind_service')->default(true);
            $table->boolean('remind_documents')->default(true);
            // Navigation
            $table->string('map_app', 10)->default('maak')->comment('maak or phone');
            $table->string('route_type', 10)->default('fastest')->comment('fastest or shortest');
            $table->boolean('avoid_tolls')->default(false);
            $table->boolean('avoid_highways')->default(false);
            $table->boolean('reroute_in_traffic')->default(true);
            $table->boolean('voice_directions')->default(true);
            $table->boolean('read_requests_aloud')->default(false);
            $table->boolean('speed_alert')->default(true);
            $table->boolean('keep_screen_on')->default(true);
            $table->boolean('dark_map_at_night')->default(true);
            $table->boolean('clock_24h')->default(false);
            // Sound
            $table->boolean('sound')->default(true);
            $table->boolean('vibration')->default(true);
            $table->boolean('ring_until_answer')->default(true);
            $table->string('request_volume', 10)->default('loud')->comment('normal, loud or loudest');
            // What passengers see
            $table->boolean('show_photo')->default(true);
            $table->boolean('show_reviews')->default(true);
            $table->boolean('show_phone')->default(false)->comment('Off = calls go through the app');
            $table->timestamps();
        });

        Schema::create('driver_service_area', function (Blueprint $table) {
            $table->foreignId('driver_id')->constrained()->cascadeOnDelete();
            $table->foreignId('service_area_id')->constrained()->cascadeOnDelete();
            $table->primary(['driver_id', 'service_area_id']);
        });

        Schema::create('driver_working_hours', function (Blueprint $table) {
            $table->id();
            $table->foreignId('driver_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('weekday')->comment('0 = Sunday to 6 = Saturday, like Carbon');
            $table->boolean('is_working')->default(true);
            $table->time('starts_at')->nullable();
            $table->time('ends_at')->nullable();
            $table->timestamps();
            $table->unique(['driver_id', 'weekday']);
        });

        // One row each time a driver goes online. Gives the online hours in Earnings.
        Schema::create('driver_shifts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('driver_id')->constrained()->cascadeOnDelete();
            $table->timestamp('started_at');
            $table->timestamp('ended_at')->nullable();
            $table->index(['driver_id', 'started_at']);
        });
    }

    public function down(): void
    {
        foreach (['driver_shifts', 'driver_working_hours', 'driver_service_area', 'driver_settings', 'vehicle_services', 'documents', 'vehicle_photos', 'vehicle_vehicle_feature', 'vehicles', 'driver_languages', 'drivers'] as $name) {
            Schema::dropIfExists($name);
        }
    }
};
