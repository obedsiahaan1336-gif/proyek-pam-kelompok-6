<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Doctor extends Model
{
    protected $guarded = [];
    protected function casts(): array
    {
        return ['is_active' => 'boolean', 'consultation_fee' => 'float'];
    }
    public function user(): BelongsTo { return $this->belongsTo(User::class); }
    public function specialization(): BelongsTo { return $this->belongsTo(Specialization::class); }
    public function schedules(): HasMany { return $this->hasMany(DoctorSchedule::class); }
    public function bookings(): HasMany { return $this->hasMany(Booking::class); }
    public function reviews(): HasMany { return $this->hasMany(Review::class); }
}
