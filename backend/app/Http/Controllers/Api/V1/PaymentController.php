<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Booking;
use App\Models\Payment;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class PaymentController extends ApiController
{
    public function store(Request $request, int $bookingId): JsonResponse
    {
        $validated = $request->validate([
            'bank_name' => 'required|string|max:100',
            'sender_name' => 'required|string|max:255',
            'proof' => 'nullable|file|image|max:2048',
        ]);

        return DB::transaction(function () use ($request, $validated, $bookingId) {
            $user = $request->user();
            $booking = Booking::lockForUpdate()->find($bookingId);

            if (!$booking) {
                return $this->fail('Booking tidak ditemukan', 404);
            }

            if ($user && $booking->patient_id !== $user->id) {
                return $this->fail('Anda tidak memiliki akses ke booking ini', 403);
            }

            if ($booking->status !== 'menunggu_pembayaran') {
                return $this->fail('Booking ini tidak dalam status menunggu pembayaran (status saat ini: ' . $booking->status . ')', 409);
            }

            $proofPath = null;
            if ($request->hasFile('proof')) {
                $proofPath = $request->file('proof')->store('payments', 'public');
            } else {
                $proofPath = 'payments/sample_transfer_proof.png';
            }

            $payment = Payment::create([
                'booking_id' => $booking->id,
                'amount' => $booking->consultation_fee,
                'bank_name' => $validated['bank_name'],
                'sender_name' => $validated['sender_name'],
                'proof_url' => $proofPath ? Storage::url($proofPath) : null,
                'status' => 'menunggu_verifikasi',
            ]);

            $booking->update([
                'status' => 'menunggu_verifikasi',
            ]);

            $booking->load(['doctor.user', 'doctor.specialization', 'payment']);

            return $this->ok([
                'payment' => $payment,
                'booking' => $booking,
            ], 'Bukti pembayaran berhasil diunggah. Menunggu verifikasi admin.', 201);
        });
    }

    public function show(Request $request, int $bookingId): JsonResponse
    {
        $user = $request->user();
        $booking = Booking::find($bookingId);

        if (!$booking) {
            return $this->fail('Booking tidak ditemukan', 404);
        }

        if ($user && $booking->patient_id !== $user->id && ($user->role ? $user->role->code : '') !== 'admin') {
            return $this->fail('Akses ditolak', 403);
        }

        $payment = Payment::where('booking_id', $bookingId)->latest('id')->first();
        if (!$payment) {
            return $this->fail('Pembayaran belum diunggah', 404);
        }

        return $this->ok($payment, 'Data pembayaran');
    }
}
