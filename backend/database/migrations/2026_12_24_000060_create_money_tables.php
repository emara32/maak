<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Payments of passengers, and the wallet and payouts of drivers.
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('trip_id')->constrained()->restrictOnDelete();
            $table->foreignId('user_id')->constrained()->restrictOnDelete()->comment('Who paid');
            $table->foreignId('payment_method_id')->nullable()->constrained()->nullOnDelete();
            $table->string('type', 10)->comment('PaymentType');
            $table->decimal('amount', 10, 2)->comment('Fare and tip');
            $table->char('currency', 3)->default('EGP');
            $table->string('status', 20)->default('pending')->index()->comment('PaymentStatus');
            $table->string('gateway', 30)->nullable();
            $table->string('gateway_reference')->nullable();
            $table->string('failure_reason')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->timestamps();
            $table->unique(['gateway', 'gateway_reference']);
        });

        Schema::create('refunds', function (Blueprint $table) {
            $table->id();
            $table->foreignId('payment_id')->constrained()->restrictOnDelete();
            $table->decimal('amount', 10, 2);
            $table->string('reason');
            $table->string('status', 20)->default('pending')->comment('pending, completed or failed');
            $table->foreignId('approved_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('gateway_reference')->nullable();
            $table->timestamp('completed_at')->nullable();
            $table->timestamps();
        });

        // The balance is always the sum of wallet_transactions. Lock this row before changing it.
        Schema::create('wallets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('driver_id')->unique()->constrained()->restrictOnDelete();
            $table->decimal('balance', 12, 2)->default(0)->comment('Can go below 0 when the driver owes cash fees');
            $table->timestamps();
        });

        Schema::create('payout_accounts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('driver_id')->constrained()->cascadeOnDelete();
            $table->string('type', 10)->comment('bank or wallet');
            $table->foreignId('bank_id')->nullable()->constrained()->restrictOnDelete();
            $table->string('account_name')->comment('Must match the national ID');
            $table->text('account_number')->comment('Encrypted. IBAN or wallet phone number');
            $table->string('last_four', 4);
            $table->string('status', 20)->default('pending')->comment('ReviewStatus');
            $table->boolean('is_main')->default(false);
            $table->timestamp('verified_at')->nullable();
            $table->timestamps();
            $table->softDeletes();
        });

        Schema::create('payouts', function (Blueprint $table) {
            $table->id();
            $table->string('number', 20)->unique()->comment('PAY-2026-004417 or WDR-2026-000318');
            $table->foreignId('driver_id')->constrained()->restrictOnDelete();
            $table->foreignId('payout_account_id')->constrained()->restrictOnDelete();
            $table->string('kind', 10)->comment('automatic or withdrawal');
            $table->decimal('amount', 10, 2);
            $table->decimal('transfer_fee', 10, 2)->default(0);
            $table->date('period_start')->nullable();
            $table->date('period_end')->nullable();
            $table->string('status', 20)->default('requested')->index()->comment('PayoutStatus');
            $table->string('failure_reason')->nullable();
            $table->string('bank_reference')->nullable();
            $table->date('expected_on')->nullable();
            $table->timestamp('processing_at')->nullable();
            $table->timestamp('received_at')->nullable();
            $table->timestamp('failed_at')->nullable();
            $table->timestamps();
            $table->index(['driver_id', 'created_at']);
        });

        // Never edited or deleted. A mistake is fixed with a new row.
        Schema::create('wallet_transactions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('wallet_id')->constrained()->restrictOnDelete();
            $table->foreignId('trip_id')->nullable()->constrained()->restrictOnDelete();
            $table->foreignId('payout_id')->nullable()->constrained()->restrictOnDelete();
            $table->string('type', 20)->comment('WalletTransactionType');
            $table->decimal('amount', 10, 2)->comment('Plus = money in, minus = money out');
            $table->decimal('balance_after', 12, 2);
            $table->string('note')->nullable();
            $table->timestamp('created_at')->useCurrent();
            $table->index(['wallet_id', 'created_at']);
            $table->unique(['trip_id', 'type'], 'wallet_trip_type_unique');
            $table->unique(['payout_id', 'type'], 'wallet_payout_type_unique');
        });
    }

    public function down(): void
    {
        foreach (['wallet_transactions', 'payouts', 'payout_accounts', 'wallets', 'refunds', 'payments'] as $name) {
            Schema::dropIfExists($name);
        }
    }
};
