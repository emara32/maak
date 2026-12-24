<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Google sign-in, codes, devices, settings and account requests.
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('social_accounts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('provider', 20)->default('google');
            $table->string('provider_user_id');
            $table->string('email')->nullable();
            $table->timestamps();
            $table->unique(['provider', 'provider_user_id']);
            $table->unique(['user_id', 'provider']);
        });

        // 6-digit codes: phone sign-up, new phone, new email, password reset, two-step sign-in.
        Schema::create('verification_codes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->nullable()->constrained()->cascadeOnDelete();
            $table->string('purpose', 30)->comment('CodePurpose');
            $table->string('channel', 10)->comment('sms or email');
            $table->string('destination')->comment('The phone number or email the code was sent to');
            $table->string('code_hash');
            $table->unsignedTinyInteger('attempts')->default(0);
            $table->timestamp('expires_at');
            $table->timestamp('used_at')->nullable();
            $table->timestamps();
            $table->index(['destination', 'purpose']);
        });

        // Active sessions screen, and where push notifications are sent.
        Schema::create('devices', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->unsignedBigInteger('access_token_id')->nullable()->index()->comment('personal_access_tokens.id (Sanctum)');
            $table->string('app', 20)->comment('passenger or driver');
            $table->string('platform', 10)->comment('android, ios or web');
            $table->string('name')->nullable()->comment('Samsung Galaxy A54');
            $table->string('app_version', 20)->nullable();
            $table->string('push_token')->nullable()->unique();
            $table->string('city')->nullable();
            $table->timestamp('last_active_at')->nullable();
            $table->timestamp('signed_out_at')->nullable();
            $table->timestamps();
        });

        // Language, appearance and accessibility settings of the app itself.
        Schema::create('user_settings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->string('locale', 2)->default('ar')->comment('ar or en');
            $table->string('theme', 10)->default('system')->comment('light, dark or system');
            $table->string('text_size', 10)->default('default')->comment('small, default, large or extra_large');
            $table->boolean('high_contrast')->default(false);
            $table->boolean('reduce_animations')->default(false);
            $table->boolean('screen_reader_support')->default(false);
            $table->boolean('voice_guidance')->default(false);
            $table->boolean('spoken_notifications')->default(false);
            $table->boolean('visual_notifications')->default(false);
            $table->string('voice_speed', 10)->default('normal')->comment('slow, normal or fast');
            $table->boolean('larger_touch_targets')->default(false);
            $table->boolean('extended_interaction_time')->default(false);
            $table->boolean('simplified_navigation')->default(false);
            $table->string('communication_mode', 20)->nullable()->comment('text, speech_to_text, text_to_speech or visual');
            $table->timestamps();
        });

        // One row per topic the person changed. No row = on.
        Schema::create('notification_preferences', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('topic', 30)->comment('NotificationTopic');
            $table->boolean('enabled')->default(true);
            $table->timestamps();
            $table->unique(['user_id', 'topic']);
        });

        // Pause my account, delete my account, download my data.
        Schema::create('account_requests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('type', 20)->comment('pause, delete or data_export');
            $table->string('status', 20)->default('pending')->index()->comment('pending, completed or cancelled');
            $table->string('reason', 50)->nullable();
            $table->text('note')->nullable();
            $table->timestamp('due_at')->nullable()->comment('Delete: 30 days. Data: 48 hours');
            $table->timestamp('completed_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['account_requests', 'notification_preferences', 'user_settings', 'devices', 'verification_codes', 'social_accounts'] as $name) {
            Schema::dropIfExists($name);
        }
    }
};
