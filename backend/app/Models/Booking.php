<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Booking extends Model
{
    /** Status yang masih memakai kuota jadwal pada tanggal kunjungan. */
    public const QUOTA_STATUSES = [
        'menunggu_pembayaran', 'menunggu_verifikasi',
        'terkonfirmasi', 'diperiksa', 'selesai',
    ];

    protected $guarded = [];
    protected $hidden = ['active_unique_key', 'queue_unique_key']; // generated column MySQL

    protected function casts(): array
    {
        return [
            'appointment_date' => 'date:Y-m-d',
            'payment_deadline' => 'datetime',
            'confirmed_at' => 'datetime',
            'cancelled_at' => 'datetime',
        ];
    }

    public function patient(): BelongsTo { return $this->belongsTo(User::class, 'patient_id'); }
    public function doctor(): BelongsTo { return $this->belongsTo(Doctor::class); }
    public function schedule(): BelongsTo { return $this->belongsTo(DoctorSchedule::class, 'schedule_id'); }
    public function payments(): HasMany { return $this->hasMany(Payment::class); }
    public function medicalRecord(): HasOne { return $this->hasOne(MedicalRecord::class); }
    public function review(): HasOne { return $this->hasOne(Review::class); }
    public function rescheduledFrom(): BelongsTo { return $this->belongsTo(Booking::class, 'rescheduled_from_id'); }
}
