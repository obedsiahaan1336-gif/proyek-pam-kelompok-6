<?php
namespace App\Http\Controllers\Api\V1;

use App\Models\Doctor;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DoctorController extends ApiController
{
    /** Cari dokter (F06): ?search=&specialization_id=&day_of_week=, publik. */
    public function index(Request $request): JsonResponse
    {
        $query = Doctor::with(['user', 'specialization'])
            ->withAvg('reviews', 'rating')
            ->withCount('reviews')
            ->where('is_active', true);

        if ($search = $request->query('search')) {
            $query->whereHas('user', fn ($q) => $q->where('name', 'like', '%'.$search.'%'));
        }
        if ($specializationId = $request->query('specialization_id')) {
            $query->where('specialization_id', $specializationId);
        }
        if ($day = $request->query('day_of_week')) {
            $query->whereHas('schedules', fn ($q) => $q->where('day_of_week', $day)->where('is_active', true));
        }

        $doctors = $query->orderBy('id')->get()->map(fn (Doctor $d) => $this->present($d));

        return $this->ok($doctors);
    }

    public function show(int $id): JsonResponse
    {
        $doctor = Doctor::with(['user', 'specialization', 'schedules' => fn ($q) => $q->where('is_active', true)->orderBy('day_of_week')->orderBy('start_time')])
            ->withAvg('reviews', 'rating')
            ->withCount('reviews')
            ->where('is_active', true)
            ->find($id);

        if (! $doctor) {
            return $this->fail('Dokter tidak ditemukan.', 404);
        }

        $data = $this->present($doctor);
        $data['bio'] = $doctor->bio;
        $data['schedules'] = $doctor->schedules->map(fn ($s) => [
            'id' => $s->id,
            'day_of_week' => $s->day_of_week,
            'start_time' => substr($s->start_time, 0, 5),
            'end_time' => substr($s->end_time, 0, 5),
            'quota' => $s->quota,
        ]);

        return $this->ok($data);
    }

    /** Jadwal dokter pada tanggal tertentu + sisa kuota (F06), publik. */
    public function schedules(Request $request, int $id): JsonResponse
    {
        $doctor = Doctor::where('is_active', true)->find($id);
        if (! $doctor) {
            return $this->fail('Dokter tidak ditemukan.', 404);
        }

        $validated = $request->validate([
            'date' => ['required', 'date_format:Y-m-d'],
        ]);
        $date = Carbon::createFromFormat('Y-m-d', $validated['date']);

        $schedules = $doctor->schedules()
            ->where('is_active', true)
            ->where('day_of_week', $date->isoWeekday())
            ->orderBy('start_time')
            ->get()
            ->map(fn ($s) => [
                'id' => $s->id,
                'doctor_id' => $s->doctor_id,
                'day_of_week' => $s->day_of_week,
                'start_time' => substr($s->start_time, 0, 5),
                'end_time' => substr($s->end_time, 0, 5),
                'quota' => $s->quota,
                'remaining_quota' => $s->remainingQuota($validated['date']),
            ]);

        return $this->ok($schedules);
    }

    private function present(Doctor $doctor): array
    {
        return [
            'id' => $doctor->id,
            'name' => $doctor->user?->name,
            'specialization_id' => $doctor->specialization_id,
            'specialization' => $doctor->specialization?->name,
            'consultation_fee' => $doctor->consultation_fee,
            'rating' => $doctor->reviews_avg_rating !== null ? round((float) $doctor->reviews_avg_rating, 2) : null,
            'review_count' => $doctor->reviews_count ?? 0,
            'photo_url' => $doctor->photo_url,
            'is_active' => $doctor->is_active,
        ];
    }
}
