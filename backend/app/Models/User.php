<?php

namespace App\Models;

use App\Enums\StaffRole;
use App\Enums\TwoFactorMethod;
use App\Enums\UserStatus;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable, SoftDeletes;

    protected $fillable = [
        'name',
        'username',
        'email',
        'phone',
        'password',
        'password_changed_at',
        'avatar_path',
        'date_of_birth',
        'two_factor_method',
        'last_seen_at',
    ];

    /** The same defaults as the database. */
    protected $attributes = [
        'status' => 'active',
    ];

    protected $hidden = ['password', 'remember_token', 'two_factor_secret', 'two_factor_backup_codes'];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'phone_verified_at' => 'datetime',
            'password' => 'hashed',
            'password_changed_at' => 'datetime',
            'date_of_birth' => 'date',
            'status' => UserStatus::class,
            'paused_until' => 'datetime',
            'staff_role' => StaffRole::class,
            'two_factor_method' => TwoFactorMethod::class,
            'two_factor_secret' => 'encrypted',
            'two_factor_backup_codes' => 'encrypted:array',
            'last_seen_at' => 'datetime',
        ];
    }

    public function passengerProfile(): HasOne
    {
        return $this->hasOne(PassengerProfile::class);
    }

    public function driver(): HasOne
    {
        return $this->hasOne(Driver::class);
    }

    public function settings(): HasOne
    {
        return $this->hasOne(UserSetting::class);
    }

    public function socialAccounts(): HasMany
    {
        return $this->hasMany(SocialAccount::class);
    }

    public function devices(): HasMany
    {
        return $this->hasMany(Device::class);
    }

    public function notificationPreferences(): HasMany
    {
        return $this->hasMany(NotificationPreference::class);
    }

    public function accountRequests(): HasMany
    {
        return $this->hasMany(AccountRequest::class);
    }

    public function savedPlaces(): HasMany
    {
        return $this->hasMany(SavedPlace::class);
    }

    public function trustedContacts(): HasMany
    {
        return $this->hasMany(TrustedContact::class);
    }

    public function paymentMethods(): HasMany
    {
        return $this->hasMany(PaymentMethod::class);
    }

    public function trips(): HasMany
    {
        return $this->hasMany(Trip::class, 'passenger_id');
    }

    public function bookedTrips(): HasMany
    {
        return $this->hasMany(Trip::class, 'booked_by_id');
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class);
    }

    public function caregiverLinks(): HasMany
    {
        return $this->hasMany(CaregiverLink::class, 'passenger_id');
    }

    public function passengerLinks(): HasMany
    {
        return $this->hasMany(CaregiverLink::class, 'caregiver_id');
    }

    public function ratingsReceived(): HasMany
    {
        return $this->hasMany(Rating::class, 'rated_id');
    }

    public function ratingsGiven(): HasMany
    {
        return $this->hasMany(Rating::class, 'rater_id');
    }

    public function supportTickets(): HasMany
    {
        return $this->hasMany(SupportTicket::class);
    }

    public function sosAlerts(): HasMany
    {
        return $this->hasMany(SosAlert::class);
    }

    public function legalAcceptances(): HasMany
    {
        return $this->hasMany(LegalAcceptance::class);
    }

    public function isStaff(): bool
    {
        return $this->staff_role !== null;
    }
}
