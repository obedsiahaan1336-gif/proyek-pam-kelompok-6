<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

/**
 * Seed data DUMMY, setara database/seed_dummy.sql tahap fondasi.
 * Semua nama, email, NIK, nomor izin, dan firebase_uid fiktif.
 * Tidak ada password: autentikasi memakai Firebase Authentication.
 * Aman dijalankan ulang (insertOrIgnore berdasarkan id eksplisit).
 */
class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $now = now();

        DB::table('roles')->insertOrIgnore([
            ['id' => 1, 'code' => 'admin', 'name' => 'Admin Rumah Sakit', 'created_at' => $now, 'updated_at' => $now],
            ['id' => 2, 'code' => 'dokter', 'name' => 'Dokter', 'created_at' => $now, 'updated_at' => $now],
            ['id' => 3, 'code' => 'pasien', 'name' => 'Pasien', 'created_at' => $now, 'updated_at' => $now],
        ]);

        DB::table('hospital_profile')->insertOrIgnore([
            'id' => 1,
            'name' => 'Rumah Sakit Aman dan Damai',
            'address' => 'Jl. Contoh Sehat No. 6, Kota Dummy',
            'latitude' => -6.2000000,
            'longitude' => 106.8166667,
            'phone' => '021-0000000',
            'email' => 'info@rs-aman-damai.example.com',
            'description' => 'Rumah sakit fiktif untuk Tugas Besar PAM Kelompok 6.',
            'updated_at' => $now,
        ]);

        DB::table('specializations')->insertOrIgnore([
            ['id' => 1, 'name' => 'Umum', 'description' => 'Pemeriksaan kesehatan umum', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 2, 'name' => 'Anak', 'description' => 'Kesehatan anak', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 3, 'name' => 'Penyakit Dalam', 'description' => 'Penyakit organ dalam', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 4, 'name' => 'Kandungan', 'description' => 'Kebidanan dan kandungan', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 5, 'name' => 'Gigi', 'description' => 'Kesehatan gigi dan mulut', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 6, 'name' => 'Mata', 'description' => 'Kesehatan mata', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
        ]);

        DB::table('users')->insertOrIgnore([
            ['id' => 1, 'role_id' => 1, 'firebase_uid' => 'dummy-admin-001', 'name' => 'Admin Dummy', 'email' => 'admin@dummy.example.com', 'phone' => '080000000001', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 2, 'role_id' => 2, 'firebase_uid' => 'dummy-dokter-001', 'name' => 'dr. Andini Dummy', 'email' => 'andini@dummy.example.com', 'phone' => '080000000002', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 3, 'role_id' => 2, 'firebase_uid' => 'dummy-dokter-002', 'name' => 'dr. Budi Dummy', 'email' => 'budi@dummy.example.com', 'phone' => '080000000003', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 4, 'role_id' => 2, 'firebase_uid' => 'dummy-dokter-003', 'name' => 'dr. Citra Dummy', 'email' => 'citra@dummy.example.com', 'phone' => '080000000004', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 5, 'role_id' => 2, 'firebase_uid' => 'dummy-dokter-004', 'name' => 'dr. Dimas Dummy', 'email' => 'dimas@dummy.example.com', 'phone' => '080000000005', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
        ]);

        DB::table('users')->insertOrIgnore([
            ['id' => 6, 'role_id' => 3, 'firebase_uid' => 'dummy-pasien-001', 'name' => 'Pasien Dummy Satu', 'email' => 'pasien1@dummy.example.com', 'phone' => '080000000006', 'nik' => '3201000000000001', 'birth_date' => '1995-05-17', 'gender' => 'perempuan', 'blood_type' => 'O', 'allergies' => 'Tidak ada', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 7, 'role_id' => 3, 'firebase_uid' => 'dummy-pasien-002', 'name' => 'Pasien Dummy Dua', 'email' => 'pasien2@dummy.example.com', 'phone' => '080000000007', 'nik' => '3201000000000002', 'birth_date' => '1990-11-02', 'gender' => 'laki_laki', 'blood_type' => 'A', 'allergies' => 'Penisilin (dummy)', 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 8, 'role_id' => 3, 'firebase_uid' => 'dummy-pasien-003', 'name' => 'Pasien Dummy Tiga', 'email' => 'pasien3@dummy.example.com', 'phone' => '080000000008', 'nik' => '3201000000000003', 'birth_date' => '2001-01-25', 'gender' => 'perempuan', 'blood_type' => 'B', 'allergies' => null, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
        ]);

        DB::table('doctors')->insertOrIgnore([
            ['id' => 1, 'user_id' => 2, 'specialization_id' => 1, 'license_number' => 'SIP-DUMMY-001', 'bio' => 'Dokter umum dummy untuk demo.', 'consultation_fee' => 75000, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 2, 'user_id' => 3, 'specialization_id' => 2, 'license_number' => 'SIP-DUMMY-002', 'bio' => 'Dokter anak dummy untuk demo.', 'consultation_fee' => 100000, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 3, 'user_id' => 4, 'specialization_id' => 3, 'license_number' => 'SIP-DUMMY-003', 'bio' => 'Dokter penyakit dalam dummy.', 'consultation_fee' => 150000, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 4, 'user_id' => 5, 'specialization_id' => 5, 'license_number' => 'SIP-DUMMY-004', 'bio' => 'Dokter gigi dummy untuk demo.', 'consultation_fee' => 90000, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
        ]);

        // Jadwal berulang: day_of_week ISO 1=Senin ... 7=Minggu.
        DB::table('doctor_schedules')->insertOrIgnore([
            ['id' => 1, 'doctor_id' => 1, 'day_of_week' => 1, 'start_time' => '09:00', 'end_time' => '12:00', 'quota' => 10, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 2, 'doctor_id' => 1, 'day_of_week' => 3, 'start_time' => '09:00', 'end_time' => '12:00', 'quota' => 10, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 3, 'doctor_id' => 1, 'day_of_week' => 5, 'start_time' => '13:00', 'end_time' => '16:00', 'quota' => 8, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 4, 'doctor_id' => 2, 'day_of_week' => 2, 'start_time' => '08:00', 'end_time' => '11:00', 'quota' => 12, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 5, 'doctor_id' => 2, 'day_of_week' => 4, 'start_time' => '08:00', 'end_time' => '11:00', 'quota' => 12, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 6, 'doctor_id' => 3, 'day_of_week' => 1, 'start_time' => '10:00', 'end_time' => '14:00', 'quota' => 6, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 7, 'doctor_id' => 3, 'day_of_week' => 3, 'start_time' => '10:00', 'end_time' => '14:00', 'quota' => 6, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
            ['id' => 8, 'doctor_id' => 4, 'day_of_week' => 6, 'start_time' => '09:00', 'end_time' => '13:00', 'quota' => 10, 'is_active' => true, 'created_at' => $now, 'updated_at' => $now],
        ]);

        // MySQL/MariaDB: insert id eksplisit otomatis menaikkan AUTO_INCREMENT.
    }
}
