<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Booking;
use App\Models\DoctorSchedule;
use App\Services\BookingService;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BookingActionController extends ApiController
{
    protected BookingService $bookingService;

    public function __construct(BookingService $bookingService)
    {
        $this->bookingService = $bookingService;
    }

    public function cancel(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'reason' => 'nullable|string|max:255',
        ]);

        return DB::transaction(function () use ($request, $id, $validated) {
            $user = $request->user();
            $booking = Booking::lockForUpdate()->find($id);

            if (!$booking) {
                return $this->fail('Booking tidak ditemukan', 404);
            }

            $userRole = $user && $user->role ? $user->role->code : 'pasien';
            if ($userRole === 'pasien' && $booking->patient_id !== $user->id) {
                return $this->fail('Akses ditolak', 403);
            }

            if (in_array($booking->status, ['diperiksa', 'selesai', 'dibatalkan'])) {
                return $this->fail('Booking dengan status ' . $booking->status . ' tidak dapat dibatalkan', 409);
            }

            // Aturan H-1: Paling lambat dibatalkan H-1 (sebelum hari pemeriksaan)
            $appointmentDate = Carbon::parse($booking->appointment_date);
            $today = Carbon::today();

            if ($appointmentDate->lessThanOrEqualTo($today)) {
                return $this->fail('Pembatalan hanya dapat dilakukan paling lambat H-1 sebelum hari pemeriksaan.', 400);
            }

            $booking->update([
                'status' => 'dibatalkan',
                'cancellation_reason' => $validated['reason'] ?? 'Dibatalkan oleh pengguna',
                'canceled_at' => now(),
            ]);

            return $this->ok($booking, 'Booking berhasil dibatalkan. Kuota jadwal telah dikembalikan.');
        });
    }

    public function reschedule(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'schedule_id' => 'required|exists:doctor_schedules,id',
            'appointment_date' => 'required|date|after_or_equal:today',
        ]);

        return DB::transaction(function () use ($request, $id, $validated) {
            $user = $request->user();
            $oldBooking = Booking::lockForUpdate()->find($id);

            if (!$oldBooking) {
                return $this->fail('Booking tidak ditemukan', 404);
            }

            $userRole = $user && $user->role ? $user->role->code : 'pasien';
            if ($userRole === 'pasien' && $oldBooking->patient_id !== $user->id) {
                return $this->fail('Akses ditolak', 403);
            }

            if (in_array($oldBooking->status, ['diperiksa', 'selesai', 'dibatalkan'])) {
                return $this->fail('Booking dengan status ' . $oldBooking->status . ' tidak dapat diubah jadwalnya', 409);
            }

            $appointmentDate = Carbon::parse($oldBooking->appointment_date);
            $today = Carbon::today();

            if ($appointmentDate->lessThanOrEqualTo($today)) {
                return $this->fail('Perubahan jadwal hanya dapat dilakukan paling lambat H-1 sebelum hari pemeriksaan.', 400);
            }

            // Buat booking baru lewat BookingService
            $newSchedule = DoctorSchedule::find($validated['schedule_id']);
            $newBooking = $this->bookingService->createBooking(
                patientId: $oldBooking->patient_id,
                doctorScheduleId: $newSchedule->id,
                appointmentDate: $validated['appointment_date'],
                complaint: $oldBooking->complaint
            );

            // Tandai booking lama dibatalkan & ditautkan
            $oldBooking->update([
                'status' => 'dibatalkan',
                'cancellation_reason' => 'Diubah jadwalnya ke booking #' . $newBooking->booking_code,
                'canceled_at' => now(),
            ]);

            $newBooking->update([
                'rescheduled_from_id' => $oldBooking->id,
            ]);

            $newBooking->load(['doctor.user', 'doctor.specialization', 'schedule']);

            return $this->ok($newBooking, 'Jadwal berhasil diperbarui.', 201);
        });
    }
}
