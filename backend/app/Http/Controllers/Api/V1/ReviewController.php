<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\Booking;
use App\Models\Review;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ReviewController extends ApiController
{
    public function store(Request $request, int $bookingId): JsonResponse
    {
        $validated = $request->validate([
            'rating' => 'required|integer|between:1,5',
            'comment' => 'nullable|string',
        ]);

        return DB::transaction(function () use ($request, $bookingId, $validated) {
            $user = $request->user();
            $booking = Booking::lockForUpdate()->find($bookingId);

            if (!$booking) {
                return $this->fail('Booking tidak ditemukan', 404);
            }

            if ($user && $booking->patient_id !== $user->id) {
                return $this->fail('Akses ditolak', 403);
            }

            if ($booking->status !== 'selesai') {
                return $this->fail('Ulasan hanya dapat diberikan untuk pemeriksaan yang sudah selesai.', 409);
            }

            $existingReview = Review::where('booking_id', $bookingId)->first();
            if ($existingReview) {
                return $this->fail('Anda sudah memberikan ulasan untuk kunjungan ini.', 409);
            }

            $review = Review::create([
                'booking_id' => $bookingId,
                'patient_id' => $booking->patient_id,
                'doctor_id' => $booking->doctor_id,
                'rating' => $validated['rating'],
                'comment' => $validated['comment'] ?? null,
            ]);

            return $this->ok($review, 'Ulasan dokter berhasil dikirim', 201);
        });
    }

    public function doctorReviews(int $doctorId): JsonResponse
    {
        $reviews = Review::where('doctor_id', $doctorId)
            ->with('patient')
            ->orderBy('id', 'desc')
            ->get();

        $avgRating = Review::where('doctor_id', $doctorId)->avg('rating') ?? 5.0;

        return $this->ok([
            'average_rating' => round($avgRating, 1),
            'reviews_count' => count($reviews),
            'reviews' => $reviews,
        ], 'Daftar ulasan dokter');
    }
}
