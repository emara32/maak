<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Lists that staff can edit without a new app version.
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('vehicle_types', function (Blueprint $table) {
            $table->id();
            $table->string('key', 30)->unique();
            $table->string('name_en');
            $table->string('name_ar');
            $table->string('description_en')->nullable();
            $table->string('description_ar')->nullable();
            $table->unsignedTinyInteger('passenger_seats')->default(4);
            $table->boolean('is_accessible')->default(false);
            $table->boolean('is_bookable')->default(true)->comment('Shown on the ride options screen');
            $table->decimal('base_fare', 10, 2);
            $table->decimal('per_km_fare', 10, 2);
            $table->decimal('per_minute_fare', 10, 2)->default(0);
            $table->decimal('booking_fee', 10, 2)->default(0);
            $table->decimal('minimum_fare', 10, 2)->default(0);
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        // Ramp, lift, extra space, straps, low step, grab handles.
        Schema::create('vehicle_features', function (Blueprint $table) {
            $table->id();
            $table->string('key', 30)->unique();
            $table->string('name_en');
            $table->string('name_ar');
            $table->boolean('needs_inspection')->default(false)->comment('Only used for matching after staff approve it');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();
        });

        // Everything a passenger can choose about their needs.
        Schema::create('accessibility_options', function (Blueprint $table) {
            $table->id();
            $table->string('key', 40)->unique();
            $table->string('category', 20)->index()->comment('AccessibilityCategory');
            $table->string('name_en');
            $table->string('name_ar');
            $table->foreignId('vehicle_feature_id')->nullable()->constrained()->restrictOnDelete()
                ->comment('The vehicle must have this feature. Empty = the driver helps, no equipment');
            $table->string('driver_tip_en')->nullable()->comment('How to help, shown to the driver');
            $table->string('driver_tip_ar')->nullable();
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('service_areas', function (Blueprint $table) {
            $table->id();
            $table->string('name_en');
            $table->string('name_ar');
            $table->string('city_en');
            $table->string('city_ar');
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->decimal('radius_km', 5, 2)->default(3);
            $table->string('demand', 10)->default('low')->comment('low, medium or high');
            $table->timestamp('demand_updated_at')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('cancellation_reasons', function (Blueprint $table) {
            $table->id();
            $table->string('audience', 20)->comment('passenger_cancel, driver_cancel or driver_decline');
            $table->string('key', 30);
            $table->string('name_en');
            $table->string('name_ar');
            $table->boolean('takes_driver_offline')->default(false)->comment('Ramp or vehicle problem');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            $table->unique(['audience', 'key']);
        });

        // "What went well?"
        Schema::create('rating_tags', function (Blueprint $table) {
            $table->id();
            $table->string('about', 10)->comment('driver or passenger');
            $table->string('key', 30);
            $table->string('name_en');
            $table->string('name_ar');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();
            $table->unique(['about', 'key']);
        });

        Schema::create('quick_messages', function (Blueprint $table) {
            $table->id();
            $table->string('sender', 10)->index()->comment('passenger or driver');
            $table->string('text_en');
            $table->string('text_ar');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();
        });

        Schema::create('ticket_categories', function (Blueprint $table) {
            $table->id();
            $table->string('kind', 20)->comment('TicketKind');
            $table->string('audience', 10)->comment('passenger or driver');
            $table->string('key', 30);
            $table->string('name_en');
            $table->string('name_ar');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            $table->unique(['kind', 'audience', 'key']);
        });

        Schema::create('banks', function (Blueprint $table) {
            $table->id();
            $table->string('name_en')->unique();
            $table->string('name_ar');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['banks', 'ticket_categories', 'quick_messages', 'rating_tags', 'cancellation_reasons', 'service_areas', 'accessibility_options', 'vehicle_features', 'vehicle_types'] as $name) {
            Schema::dropIfExists($name);
        }
    }
};
