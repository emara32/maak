<?php

namespace App\Http\Controllers\Api\Driver;

use App\Enums\ReviewStatus;
use App\Enums\TripStatus;
use App\Exceptions\ApiError;
use App\Http\Controllers\Controller;
use App\Http\Resources\PayoutAccountResource;
use App\Http\Resources\PayoutResource;
use App\Models\Trip;
use App\Services\PayoutService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class MoneyController extends Controller
{
    /** Earnings of a day, week (from Sunday) or month, with the numbers for the chart. */
    public function earnings(Request $request): JsonResponse
    {
        $input = $request->validate(['period' => ['nullable', 'in:day,week,month'], 'date' => ['nullable', 'date_format:Y-m-d']]);
        $period = $input['period'] ?? 'week';
        $date = Carbon::parse($input['date'] ?? 'now', config('maak.timezone'));
        [$from, $to] = match ($period) {
            'day' => [$date->copy()->startOfDay(), $date->copy()->endOfDay()],
            'week' => [$date->copy()->startOfWeek(Carbon::SUNDAY), $date->copy()->endOfWeek(Carbon::SATURDAY)],
            'month' => [$date->copy()->startOfMonth(), $date->copy()->endOfMonth()],
        };
        $driver = $this->driver();
        $trips = $driver->trips()->where('status', TripStatus::Completed)->whereBetween('completed_at', [$from->copy()->utc(), $to->copy()->utc()])->get();
        $shifts = $driver->shifts()->where('started_at', '<=', $to->copy()->utc())->where(fn ($q) => $q->whereNull('ended_at')->orWhere('ended_at', '>=', $from->copy()->utc()))->get();
        $minutes = $shifts->sum(fn ($shift) => max(0, max($shift->started_at, $from)->diffInMinutes(min($shift->ended_at ?? now(), $to), false)));

        $byDay = $trips->groupBy(fn (Trip $trip) => $trip->completed_at->copy()->timezone(config('maak.timezone'))->toDateString());
        $days = [];
        for ($day = $from->copy(); $day <= $to; $day->addDay()) {
            $rows = $byDay[$day->toDateString()] ?? collect();
            $days[] = ['date' => $day->toDateString(), 'earnings' => $this->sum($rows, 'driver_earnings'), 'trips' => $rows->count()];
        }

        return $this->data([
            'period' => $period, 'from' => $from->toDateString(), 'to' => $to->toDateString(),
            'earnings' => $this->sum($trips, 'driver_earnings'), 'fares' => $this->sum($trips, 'total_fare'), 'service_fees' => $this->sum($trips, 'service_fee'), 'tips' => $this->sum($trips, 'tip'),
            'trips' => $trips->count(), 'online_hours' => round($minutes / 60, 1),
            'average_per_trip' => $trips->isEmpty() ? 0 : round($this->sum($trips, 'driver_earnings') / $trips->count(), 2),
            'daily_goal' => $driver->settings?->daily_goal === null ? null : (float) $driver->settings->daily_goal, 'days' => $days,
        ]);
    }

    public function wallet(): JsonResponse
    {
        $wallet = $this->driver()->wallet()->firstOrCreate();
        $page = $wallet->transactions()->with(['trip:id,number,pickup_name,dropoff_name', 'payout:id,number'])->latest('id')->paginate($this->perPage());

        return response()->json([
            'data' => ['balance' => (float) $wallet->balance, 'currency' => 'EGP', 'transactions' => collect($page->items())->map(fn ($row) => [
                'id' => $row->id, 'type' => $row->type, 'amount' => (float) $row->amount, 'balance_after' => (float) $row->balance_after, 'note' => $row->note,
                'trip' => $row->trip ? ['id' => $row->trip->id, 'number' => $row->trip->number, 'pickup' => $row->trip->pickup_name, 'dropoff' => $row->trip->dropoff_name] : null,
                'payout_number' => $row->payout?->number, 'created_at' => $row->created_at,
            ])],
            'meta' => ['current_page' => $page->currentPage(), 'last_page' => $page->lastPage()],
        ]);
    }

    public function accounts(): JsonResponse
    {
        return $this->data(PayoutAccountResource::collection($this->driver()->payoutAccounts()->with('bank')->get()));
    }

    public function addAccount(Request $request): JsonResponse
    {
        $request->merge(['account_number' => strtoupper(preg_replace('/\s+/', '', (string) $request->input('account_number')))]);
        $input = $request->validate([
            'type' => ['required', 'in:bank,wallet'],
            'bank_id' => ['nullable', 'required_if:type,bank', 'exists:banks,id'],
            'account_name' => ['required', 'string', 'max:100'],
            'account_number' => ['required', $request->input('type') === 'wallet' ? 'regex:/^01\d{9}$/' : 'regex:/^EG\d{27}$/'],
        ]);
        $accounts = $this->driver()->payoutAccounts();
        $row = $accounts->create([
            'type' => $input['type'], 'bank_id' => $input['type'] === 'bank' ? $input['bank_id'] : null, 'account_name' => $input['account_name'],
            'account_number' => $input['account_number'], 'last_four' => substr($input['account_number'], -4), 'is_main' => ! $this->driver()->payoutAccounts()->exists(),
        ]);

        return $this->data(PayoutAccountResource::make($row->fresh()), 201);
    }

    public function mainAccount(int $account): JsonResponse
    {
        $row = $this->driver()->payoutAccounts()->findOrFail($account);
        if ($row->status !== ReviewStatus::Approved) {
            throw new ApiError('not_approved', 'This account is not confirmed yet.', 409);
        }
        DB::transaction(function () use ($row) {
            $this->driver()->payoutAccounts()->update(['is_main' => false]);
            $this->driver()->payoutAccounts()->whereKey($row->id)->update(['is_main' => true]);
        });

        return $this->accounts();
    }

    public function removeAccount(int $account): JsonResponse
    {
        $row = $this->driver()->payoutAccounts()->findOrFail($account);
        if ($row->payouts()->whereIn('status', ['requested', 'processing'])->exists()) {
            throw new ApiError('payout_open', 'A payout to this account is still on its way.', 409);
        }
        $row->delete();

        return $this->done();
    }

    public function payouts()
    {
        return PayoutResource::collection($this->driver()->payouts()->with('account.bank')->latest('id')->paginate($this->perPage()));
    }

    public function withdraw(Request $request, PayoutService $payouts): JsonResponse
    {
        $input = $request->validate(['amount' => ['required', 'numeric', 'decimal:0,2', 'min:1', 'max:1000000'], 'payout_account_id' => ['nullable', 'integer']]);
        $accounts = $this->driver()->payoutAccounts()->where('status', ReviewStatus::Approved);
        $account = isset($input['payout_account_id']) ? $accounts->findOrFail($input['payout_account_id']) : $accounts->where('is_main', true)->first();
        if (! $account) {
            throw new ApiError('no_account', 'Add a bank account or wallet, and wait until it is confirmed.', 409);
        }

        return $this->data(PayoutResource::make($payouts->create($this->driver(), $account, (float) $input['amount'], 'withdrawal')->fresh()), 201);
    }

    private function sum($trips, string $column): float
    {
        return round($trips->sum(fn (Trip $trip) => (float) $trip->{$column}), 2);
    }
}
