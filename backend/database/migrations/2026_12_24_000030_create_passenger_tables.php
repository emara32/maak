<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Passengers, their needs, places, contacts and caregivers.
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('passenger_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->text('accessibility_notes')->nullable()->comment('Encrypted. Health information');
            $table->decimal('rating_average', 3, 2)->nullable();
            $table->unsignedInteger('rating_count')->default(0);
            $table->unsignedInteger('trips_count')->default(0);
            $table->timestamps();
        });

        Schema::create('accessibility_option_passenger_profile', function (Blueprint $table) {
            $table->foreignId('passenger_profile_id')->constrained(indexName: 'aopp_profile_foreign')->cascadeOnDelete();
            $table->foreignId('accessibility_option_id')->constrained(indexName: 'aopp_option_foreign')->cascadeOnDelete();
            $table->primary(['passenger_profile_id', 'accessibility_option_id'], 'aopp_primary');
        });

        Schema::create('saved_places', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('type', 10)->default('favorite')->comment('home, work or favorite');
            $table->string('name');
            $table->string('address');
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->timestamps();
            $table->index(['user_id', 'type']);
        });

        // Trusted contacts of passengers and emergency contacts of drivers.
        Schema::create('trusted_contacts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('name');
            $table->string('phone', 20);
            $table->string('relationship', 30)->nullable();
            $table->boolean('is_primary')->default(false)->comment('Called first');
            $table->boolean('notify_on_sos')->default(true);
            $table->boolean('notify_on_trip_start')->default(false);
            $table->timestamps();
            $table->unique(['user_id', 'phone']);
        });

        // Caregiver mode: what each passenger lets their caregiver do.
        Schema::create('caregiver_links', function (Blueprint $table) {
            $table->id();
            $table->foreignId('passenger_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('caregiver_id')->constrained('users')->cascadeOnDelete();
            $table->string('status', 10)->default('pending')->index()->comment('pending, active or revoked');
            $table->boolean('can_book')->default(false);
            $table->boolean('can_track')->default(true);
            $table->boolean('can_edit_preferences')->default(false);
            $table->boolean('can_view_trips')->default(false);
            $table->boolean('can_view_contacts')->default(false);
            $table->timestamp('accepted_at')->nullable();
            $table->timestamp('revoked_at')->nullable();
            $table->timestamps();
            $table->unique(['passenger_id', 'caregiver_id']);
        });
    }

    public function down(): void
    {
        foreach (['caregiver_links', 'trusted_contacts', 'saved_places', 'accessibility_option_passenger_profile', 'passenger_profiles'] as $name) {
            Schema::dropIfExists($name);
        }
    }
};
