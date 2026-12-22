<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Booking;
use App\Models\Doctor;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DoctorPatientController extends ApiController
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

                // Dokter hanya boleh melihat pasien miliknya sendiri.
        $doctor = Doctor::where('user_id', $user->id)->first();
        if (! $doctor) {
            return $this->fail('Profil dokter untuk akun ini belum dibuat oleh admin.', 404);
        }

        $date = $request->query('date', now()->format('Y-m-d'));

        $bookings = Booking::where('doctor_id', $doctor->id)
            ->where('appointment_date', $date)
            ->whereIn('status', ['terkonfirmasi', 'diperiksa', 'selesai'])
            ->with(['patient', 'medicalRecord'])
            ->orderBy('queue_number', 'asc')
            ->get();

        return $this->ok([
            'doctor' => $doctor->load('specialization'),
            'date' => $date,
            'patients' => $bookings,
        ], 'Daftar pasien dokter');
    }

    public function updateStatus(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'status' => 'required|in:terkonfirmasi,diperiksa,selesai',
        ]);

               $doctor = Doctor::where('user_id', $request->user()->id)->first();
        $booking = Booking::find($id);
        if (!$booking || !$doctor || $booking->doctor_id !== $doctor->id) {
            return $this->fail('Booking tidak ditemukan', 404);
        }
        
        $booking->update([
            'status' => $validated['status'],
        ]);

        $booking->load(['patient', 'medicalRecord']);

        return $this->ok($booking, 'Status pemeriksaan pasien berhasil diperbarui');
    }
}
