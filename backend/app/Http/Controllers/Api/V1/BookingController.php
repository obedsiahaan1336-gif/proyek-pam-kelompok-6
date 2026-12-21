<?php
namespace App\Http\Controllers\Api\V1;

use App\Exceptions\BookingRejectedException;
use App\Models\Booking;
use App\Services\BookingService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Booking janji temu (F07). Endpoint ini dilindungi middleware dev.auth
 * sementara; setelah Firebase Auth (F01) siap, middleware diganti verifikasi
 * Firebase ID Token dan role tetap diambil dari database.
 */
class BookingController extends ApiController
{
    public function __construct(private BookingService $bookings) {}

    public function store(Request $request): JsonResponse
    {
        $patient = $request->user();
        if (! $patient->hasRole('pasien')) {
            return $this->fail('Hanya pasien yang dapat membuat booking.', 403);
        }

        $validated = $request->validate([
            'doctor_id' => ['required', 'integer'],
            'schedule_id' => ['required', 'integer'],
            'appointment_date' => ['required', 'date_format:Y-m-d'],
            'complaint' => ['nullable', 'string', 'max:1000'],
        ]);

        try {
            $booking = $this->bookings->create(
                $patient,
                (int) $validated['doctor_id'],
                (int) $validated['schedule_id'],
                $validated['appointment_date'],
                $validated['complaint'] ?? null,
            );
        } catch (BookingRejectedException $e) {
            return $this->fail($e->getMessage(), $e->status);
        }

        return $this->ok($this->present($booking), 'Booking dibuat, silakan lakukan pembayaran', 201);
    }

    public function index(Request $request): JsonResponse
    {
        $query = Booking::with(['doctor.user', 'doctor.specialization', 'schedule'])
            ->where('patient_id', $request->user()->id)
            ->orderByDesc('appointment_date')
            ->orderByDesc('id');

        if ($status = $request->query('status')) {
            $query->where('status', $status);
        }

        return $this->ok($query->get()->map(fn (Booking $b) => $this->present($b)));
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $booking = Booking::with(['doctor.user', 'doctor.specialization', 'schedule'])
            ->where('patient_id', $request->user()->id)
            ->find($id);

        if (! $booking) {
            return $this->fail('Booking tidak ditemukan.', 404);
        }

        return $this->ok($this->present($booking));
    }

    private function present(Booking $booking): array
    {
        $booking->loadMissing(['doctor.user', 'doctor.specialization', 'schedule']);

        return [
            'id' => $booking->id,
            'booking_code' => $booking->booking_code,
            'status' => $booking->status,
            'patient_id' => $booking->patient_id,
            'doctor_id' => $booking->doctor_id,
            'doctor_name' => $booking->doctor?->user?->name,
            'specialization' => $booking->doctor?->specialization?->name,
            'schedule_id' => $booking->schedule_id,
            'appointment_date' => $booking->appointment_date?->format('Y-m-d'),
            'start_time' => $booking->schedule ? substr($booking->schedule->start_time, 0, 5) : null,
            'end_time' => $booking->schedule ? substr($booking->schedule->end_time, 0, 5) : null,
            'complaint' => $booking->complaint,
            'queue_number' => $booking->queue_number,
            'consultation_fee' => $booking->doctor?->consultation_fee,
            'payment_deadline' => $booking->payment_deadline?->timezone('Asia/Jakarta')->toIso8601String(),
        ];
    }
}
