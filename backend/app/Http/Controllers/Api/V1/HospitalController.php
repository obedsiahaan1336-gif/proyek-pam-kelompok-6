<?php
namespace App\Http\Controllers\Api\V1;

use App\Models\HospitalProfile;
use Illuminate\Http\JsonResponse;

class HospitalController extends ApiController
{
    /** Profil satu rumah sakit tetap (F03/F05), publik. */
    public function show(): JsonResponse
    {
        $hospital = HospitalProfile::find(1);
        if (! $hospital) {
            return $this->fail('Profil rumah sakit belum disiapkan (jalankan seeder).', 404);
        }

        return $this->ok([
            'id' => $hospital->id,
            'name' => $hospital->name,
            'address' => $hospital->address,
            'latitude' => $hospital->latitude,
            'longitude' => $hospital->longitude,
            'phone' => $hospital->phone,
            'email' => $hospital->email,
            'description' => $hospital->description,
        ]);
    }
}
