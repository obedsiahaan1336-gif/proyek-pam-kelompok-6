<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Booking;
use App\Models\Payment;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminPaymentController extends ApiController
{
    public function index(Request $request): JsonResponse
    {
        $status = $request->query('status', 'menunggu_verifikasi');

        $query = Payment::with(['booking.doctor.user', 'booking.doctor.specialization', 'booking.patient'])
            ->orderBy('id', 'desc');

        if ($status !== 'all') {
            $query->where('status', $status);
        }

        $payments = $query->get();

        return $this->ok($payments, 'Daftar verifikasi pembayaran');
    }

    public function approve(int $id): JsonResponse
    {
        return DB::transaction(function () use ($id) {
            $payment = Payment::with('booking')->lockForUpdate()->find($id);

            if (!$payment) {
                return $this->fail('Data pembayaran tidak ditemukan', 404);
            }

            if ($payment->status !== 'menunggu_verifikasi') {
                return $this->fail('Pembayaran ini sudah diverifikasi sebelumnya', 409);
            }

            $booking = Booking::lockForUpdate()->find($payment->booking_id);
            if (!$booking) {
                return $this->fail('Booking tidak ditemukan', 404);
            }

            // Hitung nomor antrean berikutnya untuk dokter & tanggal yang sama
            $maxQueue = Booking::where('doctor_id', $booking->doctor_id)
                ->where('appointment_date', $booking->appointment_date)
                ->whereNotNull('queue_number')
                ->max('queue_number') ?? 0;

            $nextQueueNumber = $maxQueue + 1;

            // Update status pembayaran & booking
            $payment->update([
                'status' => 'disetujui',
                'verified_at' => now(),
            ]);

            $booking->update([
                'status' => 'terkonfirmasi',
                'queue_number' => $nextQueueNumber,
                'confirmed_at' => now(),
            ]);

            $booking->load(['doctor.user', 'doctor.specialization', 'patient', 'payment']);

            return $this->ok([
                'booking' => $booking,
                'payment' => $payment,
                'queue_number' => $nextQueueNumber,
                'booking_code' => $booking->booking_code,
            ], 'Pembayaran disetujui. Booking terkonfirmasi dan nomor antrean telah diterbitkan.');
        });
    }

    public function reject(Request $request, int $id): JsonResponse
    {
        $validated = $request->validate([
            'rejection_note' => 'required|string|min:3',
        ], [
            'rejection_note.required' => 'Catatan alasan penolakan wajib diisi.',
        ]);

        return DB::transaction(function () use ($id, $validated) {
            $payment = Payment::with('booking')->lockForUpdate()->find($id);

            if (!$payment) {
                return $this->fail('Data pembayaran tidak ditemukan', 404);
            }

            if ($payment->status !== 'menunggu_verifikasi') {
                return $this->fail('Pembayaran ini sudah diverifikasi sebelumnya', 409);
            }

            $booking = Booking::lockForUpdate()->find($payment->booking_id);

            $payment->update([
                'status' => 'ditolak',
                'rejection_note' => $validated['rejection_note'],
                'verified_at' => now(),
            ]);

            if ($booking) {
                $booking->update([
                    'status' => 'menunggu_pembayaran',
                ]);
            }

            return $this->ok([
                'payment' => $payment,
                'booking' => $booking,
            ], 'Pembayaran ditolak. Booking dikembalikan ke status menunggu pembayaran.');
        });
    }

    public function summary(): JsonResponse
    {
        $today = now()->format('Y-m-d');

        $totalBookingsToday = Booking::where('appointment_date', $today)->count();
        $pendingPayments = Payment::where('status', 'menunggu_verifikasi')->count();
        $confirmedBookingsToday = Booking::where('appointment_date', $today)
            ->whereIn('status', ['terkonfirmasi', 'diperiksa', 'selesai'])
            ->count();

        return $this->ok([
            'today' => $today,
            'total_bookings_today' => $totalBookingsToday,
            'pending_payments' => $pendingPayments,
            'confirmed_bookings_today' => $confirmedBookingsToday,
        ], 'Ringkasan dashboard admin');
    }
}
