<?php

namespace App\Services;

use App\Enums\NotificationTopic;
use App\Enums\PayoutStatus;
use App\Enums\WalletTransactionType;
use App\Exceptions\ApiError;
use App\Models\AppSetting;
use App\Models\Driver;
use App\Models\Payout;
use App\Models\PayoutAccount;
use App\Models\Wallet;
use Illuminate\Support\Facades\DB;

class PayoutService
{
    public function __construct(private Notifier $notifier) {}

    /** Takes the money out of the wallet at once, so it cannot be used twice. */
    public function create(Driver $driver, PayoutAccount $account, float $amount, string $kind, array $period = []): Payout
    {
        return DB::transaction(function () use ($driver, $account, $amount, $kind, $period) {
            $wallet = Wallet::where('driver_id', $driver->id)->lockForUpdate()->firstOrFail();
            if ($amount < (float) AppSetting::valueOf('minimum_withdrawal', 50)) {
                throw new ApiError('amount_too_small', 'This amount is below the minimum.');
            }
            if ($amount > (float) $wallet->balance) {
                throw new ApiError('balance_too_low', 'Your balance is not enough.', 409);
            }
            $payout = Payout::create(['driver_id' => $driver->id, 'payout_account_id' => $account->id, 'kind' => $kind, 'amount' => $amount, 'expected_on' => today()->addWeekdays(2)] + $period);
            $wallet->add(WalletTransactionType::Payout, '-'.number_format($amount, 2, '.', ''), null, $payout);

            return $payout;
        });
    }

    /** Staff moves a payout forward. A failed one goes back to the wallet. */
    public function update(Payout $payout, PayoutStatus $status, ?string $reference, ?string $reason): void
    {
        DB::transaction(function () use ($payout, $status, $reference, $reason) {
            $payout->setRawAttributes(Payout::lockForUpdate()->findOrFail($payout->id)->getAttributes(), true);
            $allowed = match ($payout->status) {
                PayoutStatus::Requested => [PayoutStatus::Processing, PayoutStatus::Received, PayoutStatus::Failed],
                PayoutStatus::Processing => [PayoutStatus::Received, PayoutStatus::Failed],
                default => [],
            };
            if (! in_array($status, $allowed, true)) {
                throw new ApiError('wrong_step', 'This step is not possible now.', 409);
            }
            $payout->forceFill(['status' => $status, $status->value.'_at' => now(), 'bank_reference' => $reference ?? $payout->bank_reference, 'failure_reason' => $reason])->save();
            if ($status === PayoutStatus::Failed) {
                $payout->driver->wallet->add(WalletTransactionType::PayoutReturned, (string) $payout->amount, null, $payout);
            }
        });

        [$title, $body] = match ($status) {
            PayoutStatus::Processing => ['Your payout is on its way', ':amount EGP is being transferred.'],
            PayoutStatus::Received => ['Your payout has arrived', ':amount EGP is in your account.'],
            PayoutStatus::Failed => ['Your payout did not go through', ':amount EGP is back in your wallet.'],
        };
        $this->notifier->send($payout->driver->user, NotificationTopic::Payments, 'payments', $title, $body, ['amount' => $payout->amount], ['payout_id' => $payout->id]);
    }
}
