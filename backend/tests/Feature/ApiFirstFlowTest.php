<?php

namespace Tests\Feature;

use Carbon\Carbon;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/**
 * Alur vertikal pertama: health, profil RS, spesialisasi, dokter + jadwal +
 * sisa kuota, dan booking pasien (dev auth sementara, bukan Firebase).
 */
class ApiFirstFlowTest extends TestCase
{
    use RefreshDatabase;

    private string $monday;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DatabaseSeeder::class);
        config(['dev.auth_enabled' => true]);
        // Senin berikutnya: jadwal id 1 (dr. Andini) praktik Senin 09.00-12.00.
        $this->monday = Carbon::now()->next(Carbon::MONDAY)->format('Y-m-d');
    }

    public function test_health_hospital_and_specializations(): void
    {
        $this->getJson('/api/v1/health')
            ->assertOk()
            ->assertJsonPath('data.status', 'ok')
            ->assertJsonPath('data.database', 'connected');

        $this->getJson('/api/v1/hospital')
            ->assertOk()
            ->assertJsonPath('data.name', 'Rumah Sakit Aman dan Damai');

        $this->getJson('/api/v1/specializations')
            ->assertOk()
            ->assertJsonCount(6, 'data');
    }

    public function test_doctors_and_schedule_remaining_quota(): void
    {
        $this->getJson('/api/v1/doctors?day_of_week=1')
            ->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.name', 'dr. Andini Dummy');

        $this->getJson('/api/v1/doctors/1/schedules?date='.$this->monday)
            ->assertOk()
            ->assertJsonPath('data.0.quota', 10)
            ->assertJsonPath('data.0.remaining_quota', 10);
    }

    public function test_patient_can_book_and_quota_decreases(): void
    {
        $response = $this->withHeader('X-Dev-User-Id', '6')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1,
                'schedule_id' => 1,
                'appointment_date' => $this->monday,
                'complaint' => 'Demam sejak kemarin',
            ]);

        $response->assertCreated()
            ->assertJsonPath('data.status', 'menunggu_pembayaran')
            ->assertJsonPath('data.doctor_name', 'dr. Andini Dummy');
        $this->assertStringStartsWith('BK-', $response->json('data.booking_code'));

        $this->getJson('/api/v1/doctors/1/schedules?date='.$this->monday)
            ->assertJsonPath('data.0.remaining_quota', 9);

        // Booking aktif ganda pada jadwal+tanggal yang sama ditolak.
        $this->withHeader('X-Dev-User-Id', '6')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1,
                'schedule_id' => 1,
                'appointment_date' => $this->monday,
            ])
            ->assertStatus(400);
    }

    public function test_booking_wrong_day_and_full_quota_are_rejected(): void
    {
        $tuesday = Carbon::parse($this->monday)->addDay()->format('Y-m-d');
        $this->withHeader('X-Dev-User-Id', '6')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1,
                'schedule_id' => 1,
                'appointment_date' => $tuesday,
            ])
            ->assertStatus(400);

        DB::table('doctor_schedules')->where('id', 1)->update(['quota' => 1]);
        $this->withHeader('X-Dev-User-Id', '6')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1,
                'schedule_id' => 1,
                'appointment_date' => $this->monday,
            ])
            ->assertCreated();

        $this->withHeader('X-Dev-User-Id', '7')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1,
                'schedule_id' => 1,
                'appointment_date' => $this->monday,
            ])
            ->assertStatus(400)
            ->assertJsonPath('message', 'Kuota jadwal pada tanggal tersebut sudah penuh.');
    }

    public function test_dev_auth_guards(): void
    {
        // Tanpa header dev auth.
        $this->postJson('/api/v1/bookings', [
            'doctor_id' => 1, 'schedule_id' => 1, 'appointment_date' => $this->monday,
        ])->assertStatus(401);

        // Admin bukan pasien.
        $this->withHeader('X-Dev-User-Id', '1')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1, 'schedule_id' => 1, 'appointment_date' => $this->monday,
            ])->assertStatus(403);

        // Dev auth dimatikan (kondisi default .env.example).
        config(['dev.auth_enabled' => false]);
        $this->withHeader('X-Dev-User-Id', '6')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1, 'schedule_id' => 1, 'appointment_date' => $this->monday,
            ])->assertStatus(401);
    }

    public function test_booking_list_only_own(): void
    {
        $this->withHeader('X-Dev-User-Id', '6')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1, 'schedule_id' => 1, 'appointment_date' => $this->monday,
            ])->assertCreated();

        $this->withHeader('X-Dev-User-Id', '6')
            ->getJson('/api/v1/bookings')
            ->assertOk()->assertJsonCount(1, 'data');

        $this->withHeader('X-Dev-User-Id', '7')
            ->getJson('/api/v1/bookings')
            ->assertOk()->assertJsonCount(0, 'data');
    }

    public function test_cancelled_booking_frees_quota(): void
    {
        DB::table('doctor_schedules')->where('id', 1)->update(['quota' => 1]);
        $this->withHeader('X-Dev-User-Id', '6')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1, 'schedule_id' => 1, 'appointment_date' => $this->monday,
            ])->assertCreated();

        DB::table('bookings')->update([
            'status' => 'dibatalkan', 'cancelled_at' => now(),
            'cancellation_reason' => 'Uji pembatalan',
        ]);

        // Kuota bebas lagi dan pasien lain bisa booking jadwal+tanggal sama.
        $this->withHeader('X-Dev-User-Id', '7')
            ->postJson('/api/v1/bookings', [
                'doctor_id' => 1, 'schedule_id' => 1, 'appointment_date' => $this->monday,
            ])->assertCreated();
    }

    public function test_mysql_generated_unique_keys_triggers_and_function(): void
    {
        if (DB::getDriverName() !== 'mysql') {
            $this->markTestSkipped('Khusus MySQL/MariaDB; SQLite memakai partial index.');
        }

        $bookingId = DB::table('bookings')->insertGetId([
            'booking_code' => 'BK-UJI-MYSQL-1', 'patient_id' => 6, 'doctor_id' => 1,
            'schedule_id' => 1, 'appointment_date' => $this->monday,
            'status' => 'menunggu_verifikasi', 'created_at' => now(), 'updated_at' => now(),
        ]);
        $this->assertSame(9, (int) DB::selectOne('SELECT sisa_kuota(1, ?) AS sisa', [$this->monday])->sisa);

        // Satu pembayaran pending per booking (generated column + unique).
        DB::table('payments')->insert([
            'booking_id' => $bookingId, 'amount' => 75000, 'status' => 'menunggu_verifikasi',
            'created_at' => now(), 'updated_at' => now(),
        ]);
        try {
            DB::table('payments')->insert([
                'booking_id' => $bookingId, 'amount' => 75000, 'status' => 'menunggu_verifikasi',
                'created_at' => now(), 'updated_at' => now(),
            ]);
            $this->fail('Pembayaran pending kedua seharusnya ditolak unique index.');
        } catch (QueryException) {
            $this->addToAssertionCount(1);
        }

        // Pembayaran ditolak tanpa catatan melanggar CHECK.
        try {
            DB::table('payments')->where('booking_id', $bookingId)->update([
                'status' => 'ditolak', 'verified_by' => 1, 'verified_at' => now(),
            ]);
            $this->fail('Penolakan pembayaran tanpa catatan seharusnya ditolak CHECK.');
        } catch (QueryException) {
            $this->addToAssertionCount(1);
        }

        // Setujui pembayaran + konfirmasi antrean 1, lalu antrean dobel ditolak.
        DB::table('payments')->where('booking_id', $bookingId)->update([
            'status' => 'disetujui', 'verified_by' => 1, 'verified_at' => now(),
        ]);
        DB::table('bookings')->where('id', $bookingId)->update([
            'status' => 'terkonfirmasi', 'queue_number' => 1, 'confirmed_at' => now(),
        ]);
        $otherId = DB::table('bookings')->insertGetId([
            'booking_code' => 'BK-UJI-MYSQL-2', 'patient_id' => 7, 'doctor_id' => 1,
            'schedule_id' => 1, 'appointment_date' => $this->monday,
            'status' => 'menunggu_pembayaran', 'created_at' => now(), 'updated_at' => now(),
        ]);
        try {
            DB::table('bookings')->where('id', $otherId)->update([
                'status' => 'terkonfirmasi', 'queue_number' => 1, 'confirmed_at' => now(),
            ]);
            $this->fail('Nomor antrean dobel seharusnya ditolak unique index.');
        } catch (QueryException) {
            $this->addToAssertionCount(1);
        }

        // Ulasan sebelum selesai dan rekam medis dokter lain ditolak trigger.
        try {
            DB::table('reviews')->insert([
                'booking_id' => $bookingId, 'patient_id' => 6, 'doctor_id' => 1,
                'rating' => 5, 'created_at' => now(), 'updated_at' => now(),
            ]);
            $this->fail('Ulasan sebelum selesai seharusnya ditolak trigger.');
        } catch (QueryException) {
            $this->addToAssertionCount(1);
        }
        try {
            DB::table('medical_records')->insert([
                'booking_id' => $bookingId, 'doctor_id' => 2, 'diagnosis' => 'Uji',
                'created_at' => now(), 'updated_at' => now(),
            ]);
            $this->fail('Rekam medis dokter lain seharusnya ditolak trigger.');
        } catch (QueryException) {
            $this->addToAssertionCount(1);
        }

        // Selesai -> rekam medis + ulasan sah.
        DB::table('bookings')->where('id', $bookingId)->update(['status' => 'selesai']);
        DB::table('medical_records')->insert([
            'booking_id' => $bookingId, 'doctor_id' => 1, 'diagnosis' => 'Uji',
            'created_at' => now(), 'updated_at' => now(),
        ]);
        DB::table('reviews')->insert([
            'booking_id' => $bookingId, 'patient_id' => 6, 'doctor_id' => 1,
            'rating' => 5, 'created_at' => now(), 'updated_at' => now(),
        ]);
        $this->assertDatabaseHas('reviews', ['booking_id' => $bookingId, 'rating' => 5]);
    }
}
