<?php

namespace App\Models;

use App\Enums\TicketKind;
use App\Enums\TicketStatus;
use App\Models\Concerns\HasNumber;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\Relations\MorphMany;

class SupportTicket extends Model
{
    use HasNumber;

    protected $fillable = [
        'user_id',
        'kind',
        'ticket_category_id',
        'trip_id',
        'about_user_id',
        'rating_id',
        'description',
        'contact_method',
        'occurred_at',
        'location',
        'is_urgent',
        'has_injury',
        'details',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'is_urgent' => false,
        'status' => 'received',
    ];

    protected function casts(): array
    {
        return [
            'kind' => TicketKind::class,
            'occurred_at' => 'datetime',
            'is_urgent' => 'boolean',
            'has_injury' => 'boolean',
            'details' => 'array',
            'status' => TicketStatus::class,
            'answered_at' => 'datetime',
            'closed_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class)->withTrashed();
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(TicketCategory::class, 'ticket_category_id');
    }

    public function trip(): BelongsTo
    {
        return $this->belongsTo(Trip::class);
    }

    public function aboutUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'about_user_id')->withTrashed();
    }

    public function rating(): BelongsTo
    {
        return $this->belongsTo(Rating::class);
    }

    public function assignee(): BelongsTo
    {
        return $this->belongsTo(User::class, 'assigned_to');
    }

    public function conversation(): HasOne
    {
        return $this->hasOne(Conversation::class);
    }

    public function attachments(): MorphMany
    {
        return $this->morphMany(Attachment::class, 'attachable');
    }

    protected function makeNumber(): string
    {
        return sprintf('RPT-%s-%05d', $this->created_at->format('Y'), $this->id);
    }
}
