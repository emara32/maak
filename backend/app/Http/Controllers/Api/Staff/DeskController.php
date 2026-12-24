<?php

namespace App\Http\Controllers\Api\Staff;

use App\Contracts\PaymentGateway;
use App\Enums\PaymentStatus;
use App\Enums\PaymentType;
use App\Enums\PayoutStatus;
use App\Enums\TicketStatus;
use App\Enums\TripStatus;
use App\Enums\UserStatus;
use App\Exceptions\ApiError;
use App\Exceptions\PaymentFailed;
use App\Http\Controllers\Controller;
use App\Http\Resources\PayoutResource;
use App\Http\Resources\SosResource;
use App\Http\Resources\TicketResource;
use App\Models\AppSetting;
use App\Models\Document;
use App\Models\Driver;
use App\Models\Payment;
use App\Models\Payout;
use App\Models\SosAlert;
use App\Models\SupportTicket;
use App\Models\Trip;
use App\Models\User;
use App\Services\PayoutService;
use App\Services\ShiftService;
use App\Services\StaffLog;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/** Support, safety and money work of the staff. */
class DeskController extends Controller
{
    public function __construct(private StaffLog $log) {}

    public function summary(): JsonResponse
    {
        return $this->data([
            'open_sos' => SosAlert::where('status', '!=', 'resolved')->count(),
            'open_tickets' => SupportTicket::whereIn('status', [TicketStatus::Received, TicketStatus::InReview])->count(),
            'urgent_tickets' => SupportTicket::whereIn('status', [TicketStatus::Received, TicketStatus::InReview])->where('is_urgent', true)->count(),
            'drivers_waiting' => Driver::where('status', 'pending')->count(),
            'documents_waiting' => Document::where('status', 'pending')->count(),
            'payouts_waiting' => Payout::where('status', PayoutStatus::Requested)->count(),
            'drivers_online' => Driver::where('is_online', true)->count(),
            'trips_now' => Trip::active()->count(),
            'trips_searching' => Trip::where('status', TripStatus::Searching)->count(),
        ]);
    }

    public function sos(Request $request)
    {
        $status = $request->validate(['status' => ['nullable', 'in:open,in_contact,resolved']])['status'] ?? null;

        return SosResource::collection(SosAlert::with(['user', 'contacts'])->when($status, fn ($q) => $q->where('status', $status))
            ->orderByRaw("case status when 'open' then 0 when 'in_contact' then 1 else 2 end")->latest('id')->paginate($this->perPage()));
    }

    public function setSos(Request $request, SosAlert $alert): JsonResponse
    {
        $input = $request->validate(['status' => ['required', 'in:in_contact,resolved'], 'note' => ['nullable', 'string', 'max:2000']]);
        $alert->forceFill([
            'status' => $input['status'], 'handled_by' => $this->me()->id, 'staff_note' => $input['note'] ?? $alert->staff_note,
            'answered_at' => $alert->answered_at ?? now(), 'resolved_at' => $input['status'] === 'resolved' ? now() : null,
        ])->save();
        $this->log->write('sos.'.$input['status'], $alert);

        return $this->data(SosResource::make($alert->fresh()));
    }

    public function tickets(Request $request)
    {
        $input = $request->validate(['status' => ['nullable', Rule::enum(TicketStatus::class)], 'mine' => ['nullable', 'boolean']]);

        return TicketResource::collection(SupportTicket::with(['user', 'aboutUser', 'category', 'attachments'])
            ->when($input['status'] ?? null, fn ($q, $status) => $q->where('status', $status))->when($request->boolean('mine'), fn ($q) => $q->where('assigned_to', $this->me()->id))
            ->orderByDesc('is_urgent')->oldest('id')->paginate($this->perPage()));
    }

    public function setTicket(Request $request, SupportTicket $ticket): JsonResponse
    {
        $input = $request->validate(['status' => ['sometimes', Rule::enum(TicketStatus::class)], 'assigned_to' => ['sometimes', 'nullable', Rule::exists('users', 'id')->whereNotNull('staff_role')]]);
        if (($input['status'] ?? null) === 'closed') {
            $input['closed_at'] = now();
        }
        $ticket->forceFill($input)->save();
        $this->log->write('ticket.updated', $ticket, $input);

        return $this->data(TicketResource::make($ticket->fresh()));
    }

    public function payouts(Request $request)
    {
        $status = $request->validate(['status' => ['nullable', Rule::enum(PayoutStatus::class)]])['status'] ?? null;

        return PayoutResource::collection(Payout::with(['driver.user', 'account.bank'])->when($status, fn ($q) => $q->where('status', $status))->oldest('id')->paginate($this->perPage()));
    }

    public function setPayout(Request $request, Payout $payout, PayoutService $payouts): JsonResponse
    {
        $input = $request->validate(['status' => ['required', 'in:processing,received,failed'], 'bank_reference' => ['nullable', 'string', 'max:100'], 'reason' => ['nullable', 'required_if:status,failed', 'string', 'max:255']]);
        $payouts->update($payout, PayoutStatus::from($input['status']), $input['bank_reference'] ?? null, $input['reason'] ?? null);
        $this->log->write('payout.'.$input['status'], $payout, $input);

        return $this->data(PayoutResource::make($payout->fresh()));
    }

    /** Sends money back to the passenger. The driver keeps what they earned. */
    public function refund(Request $request, Payment $payment, PaymentGateway $gateway): JsonResponse
    {
        $input = $request->validate(['amount' => ['required', 'numeric', 'decimal:0,2', 'min:0.01'], 'reason' => ['required', 'string', 'max:255']]);
        $refund = DB::transaction(function () use ($payment, $input) {
            $payment = Payment::lockForUpdate()->findOrFail($payment->id);
            $done = (float) $payment->refunds()->whereIn('status', ['pending', 'completed'])->sum('amount');
            $refundable = $payment->type !== PaymentType::Cash && in_array($payment->status, [PaymentStatus::Paid, PaymentStatus::PartlyRefunded], true);
            if (! $refundable || $done + (float) $input['amount'] > (float) $payment->amount + 0.001) {
                throw new ApiError('cannot_refund', 'This amount cannot be refunded.', 409);
            }

            $refund = $payment->refunds()->make($input)->forceFill(['approved_by' => $this->me()->id]);
            $refund->save();

            return $refund;
        });

        try {
            $reference = $gateway->refund($payment, (string) $input['amount']);
        } catch (PaymentFailed $e) {
            $refund->forceFill(['status' => 'failed'])->save();
            throw new ApiError('refund_failed', 'The payment company did not accept the refund.', 502);
        }
        $refund->forceFill(['status' => 'completed', 'gateway_reference' => $reference, 'completed_at' => now()])->save();
        $total = (float) $payment->refunds()->where('status', 'completed')->sum('amount');
        $payment->forceFill(['status' => $total >= (float) $payment->amount ? PaymentStatus::Refunded : PaymentStatus::PartlyRefunded])->save();
        $this->log->write('refund.approved', $payment, $input);

        return $this->data(['payment_id' => $payment->id, 'status' => $payment->status, 'refunded' => $total]);
    }

    public function setUser(Request $request, User $user, ShiftService $shifts): JsonResponse
    {
        $input = $request->validate(['status' => ['required', 'in:active,suspended'], 'reason' => ['required', 'string', 'max:255']]);
        if ($user->isStaff()) {
            throw new ApiError('not_allowed', 'You are not allowed to do this.', 403);
        }
        $user->forceFill(['status' => UserStatus::from($input['status'])])->save();
        if ($input['status'] === 'suspended') {
            $user->tokens()->delete();
            if ($user->driver) {
                $shifts->goOffline($user->driver);
            }
        }
        $this->log->write('user.'.$input['status'], $user, $input);

        return $this->data(['id' => $user->id, 'status' => $user->status]);
    }

    public function settings(): JsonResponse
    {
        return $this->data(AppSetting::all()->map->only(['key', 'value', 'description']));
    }

    public function setSetting(Request $request, AppSetting $setting): JsonResponse
    {
        $numbers = ['service_fee_percent' => [0, 50], 'offer_seconds' => [5, 120], 'search_minutes' => [1, 30], 'free_waiting_minutes' => [0, 60], 'no_show_fee' => [0, 500], 'booked_trip_reminder_minutes' => [5, 1440], 'payout_weekday' => [0, 6], 'minimum_withdrawal' => [1, 10000]];
        $rules = isset($numbers[$setting->key]) ? ['required', 'numeric', 'between:'.implode(',', $numbers[$setting->key])] : ['present'];
        $value = $request->validate(['value' => $rules])['value'] ?? null;
        $this->log->write('setting.changed', null, ['key' => $setting->key, 'from' => $setting->value, 'to' => $value]);
        $setting->update(['value' => $value]);

        return $this->data($setting->only(['key', 'value', 'description']));
    }
}
