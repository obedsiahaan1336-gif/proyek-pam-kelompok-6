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

        // Cari data dokter milik user ini
        $doctor = Doctor::where('user_id', $user ? $user->id : 2)->first();
        if (!$doctor) {
            // Fallback ke dokter pertama jika dev auth
            $doctor = Doctor::first();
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

        $booking = Booking::find($id);
        if (!$booking) {
            return $this->fail('Booking tidak ditemukan', 404);
        }

        $booking->update([
            'status' => $validated['status'],
        ]);

        $booking->load(['patient', 'medicalRecord']);

        return $this->ok($booking, 'Status pemeriksaan pasien berhasil diperbarui');
    }
}
