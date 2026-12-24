<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Notifications, app versions, settings and the staff log.
return new class extends Migration
{
    public function up(): void
    {
        // The standard Laravel table. Put "category" in data: rides, payments, account or updates.
        Schema::create('notifications', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('type');
            $table->morphs('notifiable');
            $table->text('data');
            $table->timestamp('read_at')->nullable();
            $table->timestamps();
        });

        Schema::create('app_versions', function (Blueprint $table) {
            $table->id();
            $table->string('app', 20)->comment('passenger or driver');
            $table->string('platform', 10)->comment('android or ios');
            $table->string('latest_version', 20);
            $table->string('minimum_version', 20)->comment('Older apps show the update screen');
            $table->string('store_url')->nullable();
            $table->timestamps();
            $table->unique(['app', 'platform']);
        });

        // Service fee, waiting time, maintenance and other values staff can change.
        Schema::create('app_settings', function (Blueprint $table) {
            $table->string('key', 50)->primary();
            $table->json('value')->nullable();
            $table->string('description')->nullable();
            $table->timestamps();
        });

        Schema::create('staff_actions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('staff_id')->constrained('users')->restrictOnDelete();
            $table->string('action', 50)->comment('document.approved, driver.held, refund.approved');
            $table->nullableMorphs('subject');
            $table->json('details')->nullable();
            $table->string('ip_address', 45)->nullable();
            $table->timestamp('created_at')->useCurrent()->index();
        });
    }

    public function down(): void
    {
        foreach (['staff_actions', 'app_settings', 'app_versions', 'notifications'] as $name) {
            Schema::dropIfExists($name);
        }
    }
};
