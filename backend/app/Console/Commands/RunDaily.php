<?php

namespace App\Console\Commands;

use App\Enums\NotificationTopic;
use App\Enums\ReviewStatus;
use App\Models\AccountRequest;
use App\Models\AppSetting;
use App\Models\Document;
use App\Models\Driver;
use App\Models\TripLocation;
use App\Models\VerificationCode;
use App\Services\Notifier;
use App\Services\PayoutService;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Throwable;

class RunDaily extends Command
{
    protected $signature = 'maak:daily';

    protected $description = 'Pays drivers, deletes closed accounts, warns about documents and removes old data';

    public function handle(PayoutService $payouts, Notifier $notifier): int
    {
        $this->payDrivers($payouts);

        foreach (AccountRequest::where(['type' => 'delete', 'status' => 'pending'])->where('due_at', '<=', now())->with('user')->get() as $request) {
            try {
                $this->deleteAccount($request);
            } catch (Throwable $e) {
                report($e);
            }
        }

        $soon = Document::where('status', ReviewStatus::Approved)->where(fn ($q) => $q->whereDate('expires_on', today()->addDays(30))->orWhereDate('expires_on', today()->addDays(7)))
            ->whereHas('driver.settings', fn ($q) => $q->where('remind_documents', true))->with('driver.user')->get();
        foreach ($soon as $document) {
            $newer = Document::where(['driver_id' => $document->driver_id, 'type' => $document->type, 'vehicle_id' => $document->vehicle_id])->where('id', '>', $document->id)->exists();
            if (! $newer) {
                $notifier->send($document->driver->user, NotificationTopic::Verification, 'account', 'A document expires soon', 'Upload a new copy before :date.', ['date' => $document->expires_on->toDateString()]);
            }
        }

        TripLocation::where('recorded_at', '<', now()->subDays(90))->delete();
        VerificationCode::where('created_at', '<', now()->subDays(7))->delete();

        return self::SUCCESS;
    }

    private function payDrivers(PayoutService $payouts): void
    {
        $today = now()->timezone(config('maak.timezone'));
        $kinds = $today->dayOfWeek === (int) AppSetting::valueOf('payout_weekday', 0) ? ['daily', 'weekly'] : ['daily'];
        $minimum = (float) AppSetting::valueOf('minimum_withdrawal', 50);

        $drivers = Driver::whereHas('settings', fn ($q) => $q->whereIn('payout_frequency', $kinds))->whereHas('wallet', fn ($q) => $q->where('balance', '>=', $minimum))->with(['wallet', 'settings'])->get();
        foreach ($drivers as $driver) {
            $account = $driver->payoutAccounts()->where(['is_main' => true, 'status' => ReviewStatus::Approved])->first();
            // Running twice on one day must not pay twice.
            if (! $account || $driver->payouts()->where('kind', 'automatic')->whereDate('period_end', $today->copy()->subDay()->toDateString())->exists()) {
                continue;
            }
            try {
                $days = $driver->settings->payout_frequency === 'weekly' ? 7 : 1;
                $payouts->create($driver, $account, (float) $driver->wallet->balance, 'automatic', [
                    'period_start' => $today->copy()->subDays($days)->toDateString(), 'period_end' => $today->copy()->subDay()->toDateString(),
                ]);
            } catch (Throwable $e) {
                report($e);
            }
        }
    }

    /** Removes everything that points to the person. Trips and payments stay, without a name, for the accounts. */
    private function deleteAccount(AccountRequest $request): void
    {
        $user = $request->user;
        $files = DB::transaction(function () use ($user, $request) {
            $files = [];
            if ($driver = $user->driver) {
                $files = $driver->documents->flatMap(fn ($row) => [$row->front_path, $row->back_path])->merge($driver->vehicles->flatMap->photos->pluck('path'))->filter()->all();
                $driver->documents()->delete();
                $driver->vehicles->each(fn ($vehicle) => $vehicle->photos()->delete());
                $driver->payoutAccounts()->withTrashed()->each(fn ($row) => $row->forceFill(['account_name' => '-', 'account_number' => '-'])->save());
                $driver->update(['national_id' => null, 'bio' => null, 'latitude' => null, 'longitude' => null]);
                $driver->delete();
            }
            $user->trips()->each(fn ($trip) => $trip->update(['instructions' => null]));
            foreach (['savedPlaces', 'trustedContacts', 'socialAccounts', 'devices', 'passengerProfile', 'settings', 'caregiverLinks', 'passengerLinks', 'notifications', 'tokens'] as $relation) {
                $user->{$relation}()->delete();
            }
            $user->paymentMethods()->withTrashed()->each(fn ($row) => $row->forceFill(['gateway_token' => '-', 'last_four' => null])->save());
            $user->paymentMethods()->delete();
            $request->update(['status' => 'completed', 'completed_at' => now(), 'note' => null]);
            $avatar = $user->avatar_path;
            $user->forceFill(['name' => 'Deleted account', 'username' => null, 'email' => null, 'phone' => null, 'password' => null, 'avatar_path' => null, 'date_of_birth' => null, 'two_factor_method' => null, 'two_factor_backup_codes' => null])->save();
            $user->delete();
            if ($avatar) {
                Storage::disk('public')->delete($avatar);
            }

            return $files;
        });
        Storage::disk('local')->delete($files);
    }
}
