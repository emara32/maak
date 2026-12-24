<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Accounts and sign-in. Replaces the file of the same name in a new Laravel project.
return new class extends Migration
{
    public function up(): void
    {
        // One row per person. A person is a passenger when they have a row in
        // passenger_profiles, a driver when they have one in drivers, or both.
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('username', 50)->nullable()->unique();
            $table->string('email')->nullable()->unique();
            $table->timestamp('email_verified_at')->nullable();
            $table->string('phone', 20)->nullable()->unique()->comment('International format: +201001234567');
            $table->timestamp('phone_verified_at')->nullable();
            $table->string('password')->nullable()->comment('Empty for people who only use Google');
            $table->timestamp('password_changed_at')->nullable();
            $table->string('avatar_path')->nullable();
            $table->date('date_of_birth')->nullable();
            $table->string('status', 20)->default('active')->index()->comment('UserStatus');
            $table->timestamp('paused_until')->nullable()->comment('Empty while paused = until they come back');
            $table->string('staff_role', 20)->nullable()->index()->comment('StaffRole. Empty for passengers and drivers');
            $table->string('two_factor_method', 20)->nullable()->comment('TwoFactorMethod. Empty = off');
            $table->text('two_factor_secret')->nullable()->comment('Encrypted');
            $table->text('two_factor_backup_codes')->nullable()->comment('Encrypted');
            $table->timestamp('last_seen_at')->nullable();
            $table->rememberToken();
            $table->timestamps();
            $table->softDeletes();
        });

        Schema::create('password_reset_tokens', function (Blueprint $table) {
            $table->string('email')->primary();
            $table->string('token');
            $table->timestamp('created_at')->nullable();
        });

        Schema::create('sessions', function (Blueprint $table) {
            $table->string('id')->primary();
            $table->foreignId('user_id')->nullable()->index();
            $table->string('ip_address', 45)->nullable();
            $table->text('user_agent')->nullable();
            $table->longText('payload');
            $table->integer('last_activity')->index();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('sessions');
        Schema::dropIfExists('password_reset_tokens');
        Schema::dropIfExists('users');
    }
};
