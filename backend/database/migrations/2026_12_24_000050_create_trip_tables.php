<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Trips from the request to the drop-off.
return new class extends Migration
{
    public function up(): void
    {
        // Card and wallet numbers are never stored: only the token from the payment company.
        Schema::create('payment_methods', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('type', 10)->comment('card or wallet. Cash needs no row');
            $table->string('brand', 20)->nullable()->comment('visa, mastercard, vodafone_cash');
            $table->string('last_four', 4)->nullable();
            $table->unsignedTinyInteger('expiry_month')->nullable();
            $table->unsignedSmallInteger('expiry_year')->nullable();
            $table->string('gateway', 30);
            $table->text('gateway_token')->comment('Encrypted');
            $table->boolean('is_default')->default(false);
            $table->timestamps();
            $table->softDeletes();
        });

        Schema::create('trips', function (Blueprint $table) {
            $table->id();
            $table->string('number', 20)->unique()->comment('MAK-2026-001245');
            $table->foreignId('passenger_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('booked_by_id')->constrained('users')->restrictOnDelete()->comment('The passenger, or their caregiver');
            $table->foreignId('driver_id')->nullable()->constrained()->restrictOnDelete();
            $table->foreignId('vehicle_id')->nullable()->constrained()->restrictOnDelete();
            $table->foreignId('vehicle_type_id')->constrained()->restrictOnDelete()->comment('What the passenger chose');
            $table->string('status', 20)->default('searching')->comment('TripStatus');
            $table->timestamp('scheduled_at')->nullable()->index()->comment('Empty = now');

            $table->string('pickup_name');
            $table->string('pickup_address')->nullable();
            $table->decimal('pickup_latitude', 10, 7);
            $table->decimal('pickup_longitude', 10, 7);
            $table->string('dropoff_name');
            $table->string('dropoff_address')->nullable();
            $table->decimal('dropoff_latitude', 10, 7);
            $table->decimal('dropoff_longitude', 10, 7);

            $table->text('instructions')->nullable()->comment('Encrypted. The note to the driver');
            $table->boolean('with_companion')->default(false);
            $table->boolean('with_caregiver')->default(false);

            $table->decimal('estimated_km', 7, 2);
            $table->unsignedSmallInteger('estimated_minutes');
            $table->decimal('estimated_fare', 10, 2);
            $table->decimal('actual_km', 7, 2)->nullable();
            $table->unsignedSmallInteger('actual_minutes')->nullable();
            $table->timestamp('eta_at')->nullable();

            $table->string('payment_type', 10)->default('cash')->comment('PaymentType');
            $table->foreignId('payment_method_id')->nullable()->constrained()->nullOnDelete();

            // The fare is copied here, so old receipts stay correct when prices change.
            $table->decimal('base_fare', 10, 2)->nullable();
            $table->decimal('distance_fare', 10, 2)->nullable();
            $table->decimal('time_fare', 10, 2)->nullable();
            $table->decimal('booking_fee', 10, 2)->nullable();
            $table->decimal('accessibility_fee', 10, 2)->default(0)->comment('Always 0: support is free');
            $table->decimal('waiting_fee', 10, 2)->default(0);
            $table->decimal('total_fare', 10, 2)->nullable()->comment('What the passenger pays, without the tip');
            $table->decimal('tip', 10, 2)->default(0);
            $table->decimal('service_fee_rate', 5, 2)->nullable()->comment('15.00 percent');
            $table->decimal('service_fee', 10, 2)->nullable();
            $table->decimal('driver_earnings', 10, 2)->nullable()->comment('total_fare - service_fee + tip');

            $table->timestamp('accepted_at')->nullable();
            $table->timestamp('arrived_at')->nullable();
            $table->timestamp('started_at')->nullable();
            $table->timestamp('completed_at')->nullable();
            $table->timestamp('cancelled_at')->nullable();
            $table->string('cancelled_by', 10)->nullable()->comment('passenger, driver or system');
            $table->foreignId('cancellation_reason_id')->nullable()->constrained()->nullOnDelete();
            $table->string('cancellation_note', 500)->nullable();
            $table->boolean('is_no_show')->default(false);
            $table->timestamp('driver_reminder_at')->nullable();
            $table->timestamps();

            $table->index(['passenger_id', 'status', 'created_at']);
            $table->index(['driver_id', 'status', 'completed_at']);
            $table->index(['status', 'created_at']);
        });

        // The needs for this trip. A copy: later changes to the profile do not touch it.
        Schema::create('accessibility_option_trip', function (Blueprint $table) {
            $table->foreignId('trip_id')->constrained()->cascadeOnDelete();
            $table->foreignId('accessibility_option_id')->constrained()->restrictOnDelete();
            $table->primary(['trip_id', 'accessibility_option_id']);
        });

        // Each driver who was asked, and what they answered.
        Schema::create('trip_offers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('trip_id')->constrained()->cascadeOnDelete();
            $table->foreignId('driver_id')->constrained()->restrictOnDelete();
            $table->string('status', 10)->default('pending')->comment('OfferStatus');
            $table->unsignedTinyInteger('match_percent')->nullable();
            $table->decimal('pickup_km', 6, 2)->nullable();
            $table->unsignedSmallInteger('pickup_minutes')->nullable();
            $table->foreignId('cancellation_reason_id')->nullable()->constrained()->nullOnDelete()->comment('Why it was declined');
            $table->string('decline_note')->nullable();
            $table->timestamp('expires_at');
            $table->timestamp('answered_at')->nullable();
            $table->timestamps();
            $table->unique(['trip_id', 'driver_id']);
            $table->index(['driver_id', 'status', 'expires_at']);
        });

        Schema::create('trip_events', function (Blueprint $table) {
            $table->id();
            $table->foreignId('trip_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->nullable()->constrained()->nullOnDelete()->comment('Empty = the system');
            $table->string('status', 20)->comment('The status the trip moved to');
            $table->json('details')->nullable();
            $table->timestamp('created_at')->useCurrent();
            $table->index(['trip_id', 'created_at']);
        });

        // Boarding (5 steps) and drop-off (2 steps) checks by the driver.
        Schema::create('trip_checks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('trip_id')->constrained()->cascadeOnDelete();
            $table->string('step', 30)->comment('TripCheckStep');
            $table->timestamp('checked_at');
            $table->unique(['trip_id', 'step']);
        });

        // Grows fast. Delete old rows with a scheduled job.
        Schema::create('trip_locations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('trip_id')->constrained()->cascadeOnDelete();
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->unsignedSmallInteger('speed_kmh')->nullable();
            $table->timestamp('recorded_at');
            $table->index(['trip_id', 'recorded_at']);
        });

        Schema::create('trip_shares', function (Blueprint $table) {
            $table->id();
            $table->foreignId('trip_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete()->comment('Who shares it: passenger or driver');
            $table->string('token', 64)->unique()->comment('The secret part of the live link');
            $table->timestamp('expires_at')->nullable()->comment('Empty = until the trip ends');
            $table->timestamp('stopped_at')->nullable();
            $table->timestamps();
        });

        Schema::create('trip_share_trusted_contact', function (Blueprint $table) {
            $table->foreignId('trip_share_id')->constrained()->cascadeOnDelete();
            $table->foreignId('trusted_contact_id')->constrained()->cascadeOnDelete();
            $table->primary(['trip_share_id', 'trusted_contact_id']);
        });

        Schema::create('ratings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('trip_id')->constrained()->restrictOnDelete();
            $table->foreignId('rater_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('rated_id')->constrained('users')->restrictOnDelete();
            $table->string('about', 10)->comment('driver or passenger');
            $table->unsignedTinyInteger('stars')->comment('1 to 5');
            $table->text('comment')->nullable();
            $table->text('reply')->nullable();
            $table->timestamp('replied_at')->nullable();
            $table->boolean('is_hidden')->default(false);
            $table->timestamps();
            $table->unique(['trip_id', 'rater_id']);
            $table->index(['rated_id', 'about', 'created_at']);
        });

        Schema::create('rating_rating_tag', function (Blueprint $table) {
            $table->foreignId('rating_id')->constrained()->cascadeOnDelete();
            $table->foreignId('rating_tag_id')->constrained()->cascadeOnDelete();
            $table->primary(['rating_id', 'rating_tag_id']);
        });
    }

    public function down(): void
    {
        foreach (['rating_rating_tag', 'ratings', 'trip_share_trusted_contact', 'trip_shares', 'trip_locations', 'trip_checks', 'trip_events', 'trip_offers', 'accessibility_option_trip', 'trips', 'payment_methods'] as $name) {
            Schema::dropIfExists($name);
        }
    }
};
