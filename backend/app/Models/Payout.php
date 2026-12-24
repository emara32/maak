<?php

namespace App\Models;

use App\Enums\PayoutStatus;
use App\Models\Concerns\HasNumber;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Payout extends Model
{
    use HasNumber;

    protected $fillable = [
        'driver_id',
        'payout_account_id',
        'kind',
        'amount',
        'transfer_fee',
        'period_start',
        'period_end',
        'expected_on',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'transfer_fee' => '0.00',
        'status' => 'requested',
    ];

    protected function casts(): array
    {
        return [
            'amount' => 'decimal:2',
            'transfer_fee' => 'decimal:2',
            'period_start' => 'date',
            'period_end' => 'date',
            'status' => PayoutStatus::class,
            'expected_on' => 'date',
            'processing_at' => 'datetime',
            'received_at' => 'datetime',
            'failed_at' => 'datetime',
        ];
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(Driver::class)->withTrashed();
    }

    public function account(): BelongsTo
    {
        return $this->belongsTo(PayoutAccount::class, 'payout_account_id')->withTrashed();
    }

    public function walletTransactions(): HasMany
    {
        return $this->hasMany(WalletTransaction::class);
    }

    protected function makeNumber(): string
    {
        $prefix = $this->kind === 'automatic' ? 'PAY' : 'WDR';

        return sprintf('%s-%s-%06d', $prefix, $this->created_at->format('Y'), $this->id);
    }
}
