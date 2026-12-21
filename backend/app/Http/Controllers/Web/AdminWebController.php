<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Booking;
use App\Models\Doctor;
use App\Models\DoctorSchedule;
use App\Models\Payment;
use App\Models\Role;
use App\Models\Specialization;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminWebController extends Controller
{
    public function dashboard()
    {
        $today = now()->format('Y-m-d');

        $totalBookingsToday = Booking::where('appointment_date', $today)->count();
        $pendingPayments = Payment::where('status', 'menunggu_verifikasi')->count();
        $confirmedToday = Booking::where('appointment_date', $today)
            ->whereIn('status', ['terkonfirmasi', 'diperiksa', 'selesai'])
            ->count();
        $totalDoctors = Doctor::where('is_active', true)->count();

        $recentBookings = Booking::with(['patient', 'doctor.user', 'doctor.specialization'])
            ->orderBy('id', 'desc')
            ->limit(10)
            ->get();

        return view('admin.dashboard', compact(
            'totalBookingsToday',
            'pendingPayments',
            'confirmedToday',
            'totalDoctors',
            'recentBookings'
        ));
    }

    public function specializations()
    {
        $specializations = Specialization::orderBy('id', 'asc')->get();
        return view('admin.specializations', compact('specializations'));
    }

    public function storeSpecialization(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255|unique:specializations,name',
            'description' => 'nullable|string',
        ]);

        Specialization::create([
            'name' => $validated['name'],
            'description' => $validated['description'] ?? null,
            'is_active' => true,
        ]);

        return redirect()->route('admin.specializations')->with('success', 'Poliklinik/Spesialisasi berhasil ditambahkan!');
    }

    public function doctors()
    {
        $doctors = Doctor::with(['user', 'specialization'])->orderBy('id', 'desc')->get();
        $specializations = Specialization::where('is_active', true)->get();

        return view('admin.doctors', compact('doctors', 'specializations'));
    }

    public function storeDoctor(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|max:255|unique:users,email',
            'phone' => 'nullable|string|max:20',
            'specialization_id' => 'required|exists:specializations,id',
            'license_number' => 'required|string|max:255|unique:doctors,license_number',
            'consultation_fee' => 'required|numeric|min:0',
            'bio' => 'nullable|string',
        ]);

        DB::transaction(function () use ($validated) {
            $dokterRole = Role::where('code', 'dokter')->first();

            $user = User::create([
                'role_id' => $dokterRole ? $dokterRole->id : 2,
                'firebase_uid' => 'dev-doc-uid-' . time(),
                'name' => $validated['name'],
                'email' => $validated['email'],
                'phone' => $validated['phone'] ?? null,
                'is_active' => true,
            ]);

            Doctor::create([
                'user_id' => $user->id,
                'specialization_id' => $validated['specialization_id'],
                'license_number' => $validated['license_number'],
                'consultation_fee' => $validated['consultation_fee'],
                'bio' => $validated['bio'] ?? null,
                'is_active' => true,
            ]);
        });

        return redirect()->route('admin.doctors')->with('success', 'Dokter baru berhasil ditambahkan!');
    }

    public function schedules($doctorId)
    {
        $doctor = Doctor::with(['user', 'specialization'])->findOrFail($doctorId);
        $schedules = DoctorSchedule::where('doctor_id', $doctorId)->orderBy('day_of_week')->get();

        return view('admin.schedules', compact('doctor', 'schedules'));
    }

    public function storeSchedule(Request $request, $doctorId)
    {
        $validated = $request->validate([
            'day_of_week' => 'required|integer|between:1,7',
            'start_time' => 'required|date_format:H:i',
            'end_time' => 'required|date_format:H:i|after:start_time',
            'quota' => 'required|integer|min:1',
        ]);

        DoctorSchedule::create([
            'doctor_id' => $doctorId,
            'day_of_week' => $validated['day_of_week'],
            'start_time' => $validated['start_time'],
            'end_time' => $validated['end_time'],
            'quota' => $validated['quota'],
            'is_active' => true,
        ]);

        return redirect()->route('admin.doctors.schedules', $doctorId)->with('success', 'Jadwal praktik berhasil ditambahkan!');
    }

    public function payments()
    {
        $payments = Payment::with(['booking.doctor.user', 'booking.doctor.specialization', 'booking.patient'])
            ->orderBy('id', 'desc')
            ->get();

        return view('admin.payments', compact('payments'));
    }

    public function approvePayment($paymentId)
    {
        DB::transaction(function () use ($paymentId) {
            $payment = Payment::with('booking')->lockForUpdate()->findOrFail($paymentId);

            if ($payment->status !== 'menunggu_verifikasi') {
                return;
            }

            $booking = Booking::lockForUpdate()->findOrFail($payment->booking_id);

            $maxQueue = Booking::where('doctor_id', $booking->doctor_id)
                ->where('appointment_date', $booking->appointment_date)
                ->whereNotNull('queue_number')
                ->max('queue_number') ?? 0;

            $nextQueueNumber = $maxQueue + 1;

            $payment->update([
                'status' => 'disetujui',
                'verified_at' => now(),
            ]);

            $booking->update([
                'status' => 'terkonfirmasi',
                'queue_number' => $nextQueueNumber,
                'confirmed_at' => now(),
            ]);
        });

        return redirect()->route('admin.payments')->with('success', 'Pembayaran disetujui! Booking terkonfirmasi dan nomor antrean telah diterbitkan.');
    }

    public function rejectPayment(Request $request, $paymentId)
    {
        $validated = $request->validate([
            'rejection_note' => 'required|string|min:3',
        ]);

        DB::transaction(function () use ($paymentId, $validated) {
            $payment = Payment::with('booking')->lockForUpdate()->findOrFail($paymentId);
            $booking = Booking::lockForUpdate()->find($payment->booking_id);

            $payment->update([
                'status' => 'ditolak',
                'rejection_note' => $validated['rejection_note'],
                'verified_at' => now(),
            ]);

            if ($booking) {
                $booking->update(['status' => 'menunggu_pembayaran']);
            }
        });

        return redirect()->route('admin.payments')->with('success', 'Pembayaran berhasil ditolak.');
    }
}
