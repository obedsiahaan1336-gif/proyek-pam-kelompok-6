<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Booking;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class HistoryController extends ApiController
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $bookings = Booking::where('patient_id', $user ? $user->id : 6)
            ->with(['doctor.user', 'doctor.specialization', 'medicalRecord', 'review'])
            ->orderBy('appointment_date', 'desc')
            ->get();

        return $this->ok($bookings, 'Riwayat kunjungan pasien');
    }

    public function show(Request $request, int $bookingId): JsonResponse
    {
        $user = $request->user();

        $booking = Booking::where('id', $bookingId)
            ->with(['doctor.user', 'doctor.specialization', 'patient', 'medicalRecord', 'review'])
            ->first();

        if (!$booking) {
            return $this->fail('Riwayat booking tidak ditemukan', 404);
        }

        if ($user && $booking->patient_id !== $user->id && ($user->role ? $user->role->code : '') !== 'admin') {
            return $this->fail('Akses ditolak', 403);
        }

        return $this->ok($booking, 'Detail riwayat pemeriksaan');
    }
}
