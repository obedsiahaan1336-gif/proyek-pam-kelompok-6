<?php

namespace App\Services;

use App\Exceptions\BookingRejectedException;
use App\Models\Booking;
use App\Models\Doctor;
use App\Models\DoctorSchedule;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;

/**
 * Pembuatan booking janji temu (F07).
 *
 * Keamanan kuota di MySQL: seluruh validasi + insert berjalan dalam satu
 * transaksi dan baris jadwal dikunci dengan lockForUpdate(), sehingga dua
 * booking bersamaan pada jadwal yang sama terserialisasi. Trigger dan
 * generated-column unique index MySQL (lihat migration) menegakkan aturan
 * yang sama di level database.
 */
class BookingService
{
    /** Status yang masih memakai kuota. */
    private const QUOTA_STATUSES = [
        'menunggu_pembayaran', 'menunggu_verifikasi', 'terkonfirmasi',
        'diperiksa', 'selesai',
    ];

    public function create(User $patient, int $doctorId, int $scheduleId, string $appointmentDate, ?string $complaint): Booking
    {
        $date = Carbon::createFromFormat('Y-m-d', $appointmentDate)->startOfDay();

        for ($attempt = 0; $attempt < 3; $attempt++) {
            try {
                return DB::transaction(function () use ($patient, $doctorId, $scheduleId, $appointmentDate, $complaint, $date) {
                    $doctor = Doctor::where('is_active', true)->find($doctorId);
                    if (! $doctor) {
                        throw new BookingRejectedException('Dokter tidak ditemukan atau nonaktif.', 404);
                    }

                    // Kunci baris jadwal selama transaksi: pemeriksaan kuota
                    // dan insert tidak bisa disela booking lain pada jadwal ini.
                    $schedule = DoctorSchedule::where('is_active', true)
                        ->whereKey($scheduleId)
                        ->lockForUpdate()
                        ->first();
                    if (! $schedule || $schedule->doctor_id !== $doctor->id) {
                        throw new BookingRejectedException('Jadwal bukan milik dokter yang dipilih.', 400);
                    }

                    if ((int) $date->isoWeekday() !== (int) $schedule->day_of_week) {
                        throw new BookingRejectedException('Tanggal kunjungan tidak cocok dengan hari jadwal praktik.', 400);
                    }

                    $appointmentAt = Carbon::parse($appointmentDate.' '.$schedule->start_time);
                    if ($appointmentAt->isPast()) {
                        throw new BookingRejectedException('Tanggal/jam kunjungan sudah lewat.', 400);
                    }

                    $duplicate = Booking::where('patient_id', $patient->id)
                        ->where('schedule_id', $schedule->id)
                        ->whereDate('appointment_date', $appointmentDate)
                        ->whereNotIn('status', ['dibatalkan', 'ditolak'])
                        ->exists();
                    if ($duplicate) {
                        throw new BookingRejectedException('Anda sudah punya booking aktif pada jadwal dan tanggal yang sama.', 400);
                    }

                    $used = Booking::where('schedule_id', $schedule->id)
                        ->whereDate('appointment_date', $appointmentDate)
                        ->whereIn('status', self::QUOTA_STATUSES)
                        ->count();
                    if ($used >= (int) $schedule->quota) {
                        throw new BookingRejectedException('Kuota jadwal pada tanggal tersebut sudah penuh.', 400);
                    }

                    // Batas bayar: 2 jam dari sekarang atau sebelum jam praktik.
                    $deadline = now()->addHours(2)->min($appointmentAt);

                    $sequence = Booking::whereDate('appointment_date', $appointmentDate)->count() + 1;
                    $code = 'BK-'.Carbon::parse($appointmentDate)->format('Ymd').'-'.str_pad((string) $sequence, 4, '0', STR_PAD_LEFT);

                    return Booking::create([
                        'booking_code' => $code,
                        'patient_id' => $patient->id,
                        'doctor_id' => $doctor->id,
                        'schedule_id' => $schedule->id,
                        'appointment_date' => $appointmentDate,
                        'complaint' => $complaint,
                        'status' => 'menunggu_pembayaran',
                        'payment_deadline' => $deadline,
                    ]);
                });
            } catch (QueryException $e) {
                $message = $e->getMessage();
                if (str_contains($message, 'kuota jadwal')) {
                    throw new BookingRejectedException('Kuota jadwal pada tanggal tersebut sudah penuh.', 400);
                }
                if (str_contains($message, 'uq_booking_aktif_pasien') || str_contains($message, 'active_unique_key')) {
                    throw new BookingRejectedException('Anda sudah punya booking aktif pada jadwal dan tanggal yang sama.', 400);
                }
                if ((str_contains($message, 'booking_code') || str_contains($message, 'bookings_booking_code_unique')) && $attempt < 2) {
                    continue; // kode bentrok antar-jadwal, coba nomor urut berikutnya
                }
                throw $e;
            }
        }

        throw new BookingRejectedException('Booking gagal dibuat, silakan coba lagi.', 400);
    }
}
