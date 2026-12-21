<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Booking;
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

        return DB::transaction(function () use ($validated, $bookingId) {
            $booking = Booking::lockForUpdate()->find($bookingId);

            if (!$booking) {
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

    public function show(int $bookingId): JsonResponse
    {
        $record = MedicalRecord::where('booking_id', $bookingId)->first();
        if (!$record) {
            return $this->fail('Rekam medis belum ada', 404);
        }

        return $this->ok($record, 'Detail rekam medis');
    }
}
