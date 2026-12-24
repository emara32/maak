<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\ServiceAreaResource;
use App\Models\AccessibilityOption;
use App\Models\AppSetting;
use App\Models\AppVersion;
use App\Models\Bank;
use App\Models\CancellationReason;
use App\Models\Faq;
use App\Models\LegalDocument;
use App\Models\QuickMessage;
use App\Models\RatingTag;
use App\Models\SafetyGuide;
use App\Models\ServiceArea;
use App\Models\TicketCategory;
use App\Models\VehicleFeature;
use App\Models\VehicleType;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;

class CatalogController extends Controller
{
    /** Every list the app needs, in one call at the start. */
    public function index(): JsonResponse
    {
        return $this->data([
            'vehicle_types' => VehicleType::where('is_active', true)->orderBy('sort_order')->get()->map(fn ($type) => [
                'key' => $type->key, 'name' => $this->text($type, 'name'), 'description' => $this->text($type, 'description'),
                'passenger_seats' => $type->passenger_seats, 'is_accessible' => $type->is_accessible, 'is_bookable' => $type->is_bookable,
            ]),
            'vehicle_features' => VehicleFeature::orderBy('sort_order')->get()->map(fn ($row) => $this->item($row)),
            'accessibility_options' => $this->active(AccessibilityOption::class)->map(fn ($row) => $this->item($row) + ['category' => $row->category]),
            'cancellation_reasons' => $this->active(CancellationReason::class)->groupBy('audience')->map->map(fn ($row) => $this->item($row)),
            'rating_tags' => RatingTag::orderBy('sort_order')->get()->groupBy('about')->map->map(fn ($row) => $this->item($row)),
            'quick_messages' => QuickMessage::orderBy('sort_order')->get()->groupBy('sender')->map->map(fn ($row) => $this->text($row, 'text')),
            'ticket_categories' => $this->active(TicketCategory::class)->groupBy(fn ($row) => $row->kind->value)->map->map(fn ($row) => $this->item($row) + ['audience' => $row->audience]),
            'banks' => Bank::where('is_active', true)->get()->map(fn ($row) => ['id' => $row->id, 'name' => $this->text($row, 'name')]),
            'service_areas' => ServiceAreaResource::collection(ServiceArea::where('is_active', true)->get()),
            'settings' => AppSetting::whereIn('key', ['offer_seconds', 'free_waiting_minutes', 'minimum_withdrawal', 'service_fee_percent', 'emergency_numbers', 'support_phone', 'support_email', 'maintenance'])->get()->mapWithKeys(fn ($row) => [$row->key => $row->value]),
        ]);
    }

    public function faqs(Request $request): JsonResponse
    {
        $audience = $request->validate(['audience' => ['required', 'in:passenger,driver']])['audience'];

        return $this->data(Faq::where(['audience' => $audience, 'is_active' => true])->orderBy('sort_order')->get()->map(fn ($row) => [
            'id' => $row->id, 'topic' => $row->topic, 'question' => $this->text($row, 'question'), 'answer' => $this->text($row, 'answer'),
        ]));
    }

    public function safetyGuides(): JsonResponse
    {
        return $this->data(SafetyGuide::orderBy('sort_order')->get()->groupBy('stage')->map->map(fn ($row) => [
            'title' => $this->text($row, 'title'), 'text' => $this->text($row, 'text'),
        ]));
    }

    public function version(Request $request): JsonResponse
    {
        $input = $request->validate(['app' => ['required', 'in:passenger,driver'], 'platform' => ['required', 'in:android,ios'], 'version' => ['required', 'regex:/^\d+(\.\d+){0,3}$/']]);
        $row = AppVersion::where(['app' => $input['app'], 'platform' => $input['platform']])->firstOrFail();

        return $this->data([
            'latest' => $row->latest_version, 'minimum' => $row->minimum_version, 'store_url' => $row->store_url,
            'must_update' => version_compare($input['version'], $row->minimum_version, '<'),
            'can_update' => version_compare($input['version'], $row->latest_version, '<'),
            'maintenance' => AppSetting::valueOf('maintenance'),
        ]);
    }

    public function legal(string $type, Request $request): JsonResponse
    {
        $audience = $request->validate(['audience' => ['required', 'in:passenger,driver']])['audience'];
        $row = LegalDocument::where(compact('type', 'audience'))->where('published_at', '<=', now())->latest('published_at')->firstOrFail();

        return $this->data(['id' => $row->id, 'type' => $row->type, 'version' => $row->version, 'body' => $this->text($row, 'body'), 'published_at' => $row->published_at]);
    }

    public function acceptLegal(LegalDocument $document, Request $request): JsonResponse
    {
        abort_unless($document->published_at?->isPast(), 404);
        $this->me()->legalAcceptances()->firstOrCreate(['legal_document_id' => $document->id], ['accepted_at' => now(), 'ip_address' => $request->ip()]);

        return $this->done();
    }

    private function active(string $model): Collection
    {
        return $model::where('is_active', true)->orderBy('sort_order')->get();
    }

    private function item(object $row): array
    {
        return ['key' => $row->key, 'name' => $this->text($row, 'name')];
    }

    private function text(object $row, string $field): ?string
    {
        return $row->{$field.'_'.app()->getLocale()};
    }
}
