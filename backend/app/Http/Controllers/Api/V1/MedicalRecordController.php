<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Booking;
use App\Models\Doctor;
use App\Models\MedicalRecord;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class MedicalRecordController extends ApiController
{
    public function updateOrCreate(Request $request, int $bookingId): JsonResponse
    {
        $validated = $request->validate([
            'diagnosis' => 'required|string',
            'treatment' => 'nullable|string',
            'prescription' => 'nullable|string',
            'notes' => 'nullable|string',
            'complete_examination' => 'sometimes|boolean',
        ]);

        $doctor = Doctor::where('user_id', $request->user()->id)->first();

        return DB::transaction(function () use ($validated, $bookingId, $doctor) {
            $booking = Booking::lockForUpdate()->find($bookingId);

            // Dokter hanya boleh mencatat hasil pemeriksaan pasien miliknya.
            if (!$booking || !$doctor || $booking->doctor_id !== $doctor->id) {
                return $this->fail('Booking tidak ditemukan', 404);
            }

            $record = MedicalRecord::updateOrCreate(
                ['booking_id' => $bookingId],
                [
                    'diagnosis' => $validated['diagnosis'],
                    'treatment' => $validated['treatment'] ?? null,
                    'prescription' => $validated['prescription'] ?? null,
                    'notes' => $validated['notes'] ?? null,
                    'doctor_id' => $booking->doctor_id,
                    'patient_id' => $booking->patient_id,
                ]
            );

            if (!empty($validated['complete_examination'])) {
                $booking->update(['status' => 'selesai']);
            } else if ($booking->status === 'terkonfirmasi') {
                $booking->update(['status' => 'diperiksa']);
            }

            $record->load(['booking.patient', 'booking.doctor.user']);

            return $this->ok($record, 'Rekam medis pemeriksaan berhasil disimpan.');
        });
    }

    public function show(Request $request, int $bookingId): JsonResponse
    {
        $doctor = Doctor::where('user_id', $request->user()->id)->first();
        $record = MedicalRecord::where('booking_id', $bookingId)
            ->where('doctor_id', $doctor?->id)
            ->first();
        if (!$record) {
            return $this->fail('Rekam medis belum ada', 404);
        }

        return $this->ok($record, 'Detail rekam medis');
    }
}