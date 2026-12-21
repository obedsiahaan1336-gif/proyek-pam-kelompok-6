<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;

class HospitalProfile extends Model
{
    protected $table = 'hospital_profile';
    public $incrementing = false;
    public $timestamps = false;
    protected $guarded = [];

    protected function casts(): array
    {
        return ['latitude' => 'float', 'longitude' => 'float'];
    }
}
