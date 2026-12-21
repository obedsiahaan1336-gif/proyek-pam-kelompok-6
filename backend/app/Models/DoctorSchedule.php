<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class DoctorSchedule extends Model
{
    protected $guarded = [];
    protected function casts(): array { return ['is_active' => 'boolean']; }
    public function doctor(): BelongsTo { return $this->belongsTo(Doctor::class); }
    public function bookings(): HasMany { return $this->hasMany(Booking::class, 'schedule_id'); }

    /** Sisa kuota pada satu tanggal kunjungan tertentu. */
    public function remainingQuota(string $date): int
    {
        $used = $this->bookings()
            ->whereDate('appointment_date', $date)
            ->whereIn('status', Booking::QUOTA_STATUSES)
            ->count();

        return max(0, $this->quota - $used);
    }
}
