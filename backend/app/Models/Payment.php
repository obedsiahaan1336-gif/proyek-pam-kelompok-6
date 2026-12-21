<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Payment extends Model
{
    protected $guarded = [];
    protected $hidden = ['pending_unique_key', 'approved_unique_key']; // generated column MySQL
    protected function casts(): array
    {
        return ['amount' => 'float', 'verified_at' => 'datetime'];
    }
    public function booking(): BelongsTo { return $this->belongsTo(Booking::class); }
    public function verifiedBy(): BelongsTo { return $this->belongsTo(User::class, 'verified_by'); }
}
