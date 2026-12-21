<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class MedicalRecord extends Model
{
    protected $guarded = [];
    public function booking(): BelongsTo { return $this->belongsTo(Booking::class); }
    public function doctor(): BelongsTo { return $this->belongsTo(Doctor::class); }
}
