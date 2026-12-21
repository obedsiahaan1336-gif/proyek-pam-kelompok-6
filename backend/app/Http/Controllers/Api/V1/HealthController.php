<?php
namespace App\Http\Controllers\Api\V1;

use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class HealthController extends ApiController
{
    public function __invoke(): JsonResponse
    {
        $database = 'connected';
        try {
            DB::select('select 1');
        } catch (\Throwable) {
            $database = 'unavailable';
        }

        return $this->ok([
            'status' => 'ok',
            'app' => config('app.name'),
            'database' => $database,
            'time' => now()->toIso8601String(),
        ]);
    }
}
