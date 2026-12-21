<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\DoctorSchedule;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AdminScheduleController extends ApiController
{
    public function store(Request $request, int $doctorId): JsonResponse
    {
        $validated = $request->validate([
            'day_of_week' => 'required|integer|between:1,7',
            'start_time' => 'required|date_format:H:i',
            'end_time' => 'required|date_format:H:i|after:start_time',
            'quota' => 'required|integer|min:1',
        ]);

        $schedule = DoctorSchedule::create([
            'doctor_id' => $doctorId,
            'day_of_week' => $validated['day_of_week'],
            'start_time' => $validated['start_time'],
            'end_time' => $validated['end_time'],
            'quota' => $validated['quota'],
            'is_active' => true,
        ]);

        return $this->ok($schedule, 'Jadwal praktik berhasil ditambahkan', 201);
    }

    public function update(Request $request, int $id): JsonResponse
    {
        $schedule = DoctorSchedule::find($id);
        if (!$schedule) {
            return $this->fail('Jadwal tidak ditemukan', 404);
        }

        $validated = $request->validate([
            'day_of_week' => 'sometimes|integer|between:1,7',
            'start_time' => 'sometimes|date_format:H:i',
            'end_time' => 'sometimes|date_format:H:i|after:start_time',
            'quota' => 'sometimes|integer|min:1',
            'is_active' => 'sometimes|boolean',
        ]);

        $schedule->update($validated);

        return $this->ok($schedule, 'Jadwal praktik berhasil diperbarui');
    }

    public function destroy(int $id): JsonResponse
    {
        $schedule = DoctorSchedule::find($id);
        if (!$schedule) {
            return $this->fail('Jadwal tidak ditemukan', 404);
        }

        $schedule->update(['is_active' => false]);

        return $this->ok($schedule, 'Jadwal praktik dinonaktifkan');
    }
}
