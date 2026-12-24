<?php

namespace App\Models;

use App\Enums\WalletTransactionType;
use Brick\Math\BigDecimal;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\DB;

class Wallet extends Model
{
    protected $fillable = [
        'driver_id',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'balance' => '0.00',
    ];

    protected function casts(): array
    {
        return [
            'balance' => 'decimal:2',
        ];
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(Driver::class);
    }

    public function transactions(): HasMany
    {
        return $this->hasMany(WalletTransaction::class);
    }

    /** The only way to change the balance: one new row and the new total, together. */
    public function add(WalletTransactionType $type, string $amount, ?Trip $trip = null, ?Payout $payout = null, ?string $note = null): WalletTransaction
    {
        return DB::transaction(function () use ($type, $amount, $trip, $payout, $note) {
            $wallet = static::lockForUpdate()->findOrFail($this->id);
            $wallet->balance = (string) BigDecimal::of($wallet->balance)->plus($amount)->toScale(2);
            $wallet->save();
            $this->setRawAttributes($wallet->getAttributes(), true);

            return $this->transactions()->create([
                'type' => $type,
                'amount' => $amount,
                'balance_after' => $wallet->balance,
                'trip_id' => $trip?->id,
                'payout_id' => $payout?->id,
                'note' => $note,
            ]);
        });
    }
}
