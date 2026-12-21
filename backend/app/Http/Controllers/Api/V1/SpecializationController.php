<?php
namespace App\Http\Controllers\Api\V1;

use App\Models\Specialization;
use Illuminate\Http\JsonResponse;

class SpecializationController extends ApiController
{
    /** Daftar poliklinik/spesialisasi aktif (F03 baca, F06 filter), publik. */
    public function index(): JsonResponse
    {
        $items = Specialization::where('is_active', true)
            ->orderBy('name')
            ->get()
            ->map(fn (Specialization $s) => [
                'id' => $s->id,
                'name' => $s->name,
                'description' => $s->description,
            ]);

        return $this->ok($items);
    }
}
