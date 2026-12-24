<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// SOS, reports, chat, help and legal text.
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('sos_alerts', function (Blueprint $table) {
            $table->id();
            $table->string('number', 20)->unique()->comment('SOS-2026-0093');
            $table->foreignId('user_id')->constrained()->restrictOnDelete();
            $table->foreignId('trip_id')->nullable()->constrained()->restrictOnDelete();
            $table->decimal('latitude', 10, 7)->nullable();
            $table->decimal('longitude', 10, 7)->nullable();
            $table->string('address')->nullable();
            $table->string('status', 20)->default('open')->index()->comment('open, in_contact or resolved');
            $table->foreignId('handled_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('answered_at')->nullable();
            $table->timestamp('safe_at')->nullable()->comment('The person tapped "I am safe now"');
            $table->timestamp('resolved_at')->nullable();
            $table->text('staff_note')->nullable();
            $table->timestamps();
        });

        // A copy of the name and phone, in case the contact is removed later.
        Schema::create('sos_alert_contacts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('sos_alert_id')->constrained()->cascadeOnDelete();
            $table->foreignId('trusted_contact_id')->nullable()->constrained()->nullOnDelete();
            $table->string('name');
            $table->string('phone', 20);
            $table->timestamp('notified_at')->nullable();
            $table->timestamps();
        });

        // Questions, problems, incidents, accidents and concerns, from passengers and drivers.
        Schema::create('support_tickets', function (Blueprint $table) {
            $table->id();
            $table->string('number', 20)->unique()->comment('RPT-2026-00761');
            $table->foreignId('user_id')->constrained()->restrictOnDelete()->comment('Who sent it');
            $table->string('kind', 20)->comment('TicketKind');
            $table->foreignId('ticket_category_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('trip_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('about_user_id')->nullable()->constrained('users')->nullOnDelete()->comment('Never shown to that person');
            $table->foreignId('rating_id')->nullable()->constrained()->nullOnDelete()->comment('A reported review');
            $table->text('description')->nullable();
            $table->string('contact_method', 10)->nullable()->comment('phone, email or app');
            $table->timestamp('occurred_at')->nullable();
            $table->string('location')->nullable();
            $table->boolean('is_urgent')->default(false);
            $table->boolean('has_injury')->nullable();
            $table->json('details')->nullable()->comment('Accident checks and the other plate');
            $table->string('status', 20)->default('received')->index()->comment('TicketStatus');
            $table->foreignId('assigned_to')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('answered_at')->nullable();
            $table->timestamp('closed_at')->nullable();
            $table->timestamps();
            $table->index(['user_id', 'created_at']);
        });

        // One chat per trip (passenger and driver) or per support ticket.
        Schema::create('conversations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('trip_id')->nullable()->unique()->constrained()->cascadeOnDelete();
            $table->foreignId('support_ticket_id')->nullable()->unique()->constrained()->cascadeOnDelete();
            $table->timestamp('last_message_at')->nullable();
            $table->timestamps();
        });

        Schema::create('messages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('conversation_id')->constrained()->cascadeOnDelete();
            $table->foreignId('sender_id')->nullable()->constrained('users')->nullOnDelete()->comment('Empty = automatic message');
            $table->string('type', 10)->default('text')->comment('text, voice or file');
            $table->text('body')->nullable()->comment('For voice: the text of the recording');
            $table->timestamp('read_at')->nullable();
            $table->timestamps();
            $table->index(['conversation_id', 'created_at']);
        });

        // Files of tickets and messages.
        Schema::create('attachments', function (Blueprint $table) {
            $table->id();
            $table->morphs('attachable');
            $table->foreignId('uploaded_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('path')->comment('Private disk');
            $table->string('original_name')->nullable();
            $table->string('mime_type', 100);
            $table->unsignedInteger('size_bytes')->comment('10 MB at most');
            $table->timestamps();
        });

        Schema::create('faqs', function (Blueprint $table) {
            $table->id();
            $table->string('audience', 10)->comment('passenger or driver');
            $table->string('topic', 30);
            $table->string('question_en');
            $table->string('question_ar');
            $table->text('answer_en');
            $table->text('answer_ar');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            $table->index(['audience', 'topic']);
        });

        Schema::create('safety_guides', function (Blueprint $table) {
            $table->id();
            $table->string('stage', 10)->index()->comment('before, boarding or driving');
            $table->string('title_en');
            $table->string('title_ar');
            $table->string('text_en');
            $table->string('text_ar');
            $table->unsignedSmallInteger('sort_order')->default(0);
            $table->timestamps();
        });

        Schema::create('legal_documents', function (Blueprint $table) {
            $table->id();
            $table->string('type', 20)->comment('terms, privacy or driver_agreement');
            $table->string('audience', 10)->comment('passenger or driver');
            $table->string('version', 10);
            $table->longText('body_en');
            $table->longText('body_ar');
            $table->timestamp('published_at')->nullable();
            $table->timestamps();
            $table->unique(['type', 'audience', 'version']);
        });

        Schema::create('legal_acceptances', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('legal_document_id')->constrained()->restrictOnDelete();
            $table->string('ip_address', 45)->nullable();
            $table->timestamp('accepted_at');
            $table->unique(['user_id', 'legal_document_id']);
        });
    }

    public function down(): void
    {
        foreach (['legal_acceptances', 'legal_documents', 'safety_guides', 'faqs', 'attachments', 'messages', 'conversations', 'support_tickets', 'sos_alert_contacts', 'sos_alerts'] as $name) {
            Schema::dropIfExists($name);
        }
    }
};
