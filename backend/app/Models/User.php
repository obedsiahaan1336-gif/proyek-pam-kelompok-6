<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;

/**
 * Pengguna semua role. Tidak ada password lokal: autentikasi memakai
 * Firebase Authentication (F01), database hanya menyimpan firebase_uid.
 */
class User extends Authenticatable
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'birth_date' => 'date',
            'is_active' => 'boolean',
        ];
    }

    public function role(): BelongsTo { return $this->belongsTo(Role::class); }
    public function doctor(): HasOne { return $this->hasOne(Doctor::class); }
    public function bookings(): HasMany { return $this->hasMany(Booking::class, 'patient_id'); }

    public function hasRole(string $code): bool
    {
        return $this->role?->code === $code;
    }
}
