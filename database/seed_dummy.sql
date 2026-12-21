-- ============================================================================
-- Seed data DUMMY untuk pengembangan dan demo.
-- Semua nama, email, NIK, nomor izin, dan firebase_uid di berkas ini fiktif
-- dan ditandai dummy. TIDAK ada password di sini: autentikasi memakai
-- Firebase Authentication, database hanya menyimpan firebase_uid.
-- Jalankan setelah database/schema.sql pada database kosong:
--   mysql -u root -p pam_kelompok6 < database/seed_dummy.sql
-- INSERT IGNORE membuat seed aman dijalankan ulang; id dummy tetap stabil.
-- ============================================================================

SET NAMES utf8mb4;

INSERT IGNORE INTO roles (id, code, name) VALUES
    (1, 'admin',  'Admin Rumah Sakit'),
    (2, 'dokter', 'Dokter'),
    (3, 'pasien', 'Pasien');

-- Rumah sakit fiktif; koordinat contoh (dummy) untuk pengujian peta.
INSERT IGNORE INTO hospital_profile (id, name, address, latitude, longitude, phone, email, description)
VALUES (
    1,
    'Rumah Sakit Aman dan Damai',
    'Jl. Contoh Sehat No. 6, Kota Dummy',
    -6.2000000,
    106.8166667,
    '021-0000000',
    'info@rs-aman-damai.example.com',
    'Rumah sakit fiktif untuk Tugas Besar PAM Kelompok 6.'
);

INSERT IGNORE INTO specializations (id, name, description) VALUES
    (1, 'Umum',          'Pemeriksaan kesehatan umum'),
    (2, 'Anak',          'Kesehatan anak'),
    (3, 'Penyakit Dalam','Penyakit organ dalam'),
    (4, 'Kandungan',     'Kebidanan dan kandungan'),
    (5, 'Gigi',          'Kesehatan gigi dan mulut'),
    (6, 'Mata',          'Kesehatan mata');

-- Akun dummy. firebase_uid dummy diganti uid asli setelah Firebase dibuat,
-- atau akun dibuat ulang lewat proses registrasi aplikasi.
INSERT IGNORE INTO users (id, role_id, firebase_uid, name, email, phone) VALUES
    (1, 1, 'dummy-admin-001',  'Admin Dummy',          'admin@dummy.example.com',   '080000000001'),
    (2, 2, 'dummy-dokter-001', 'dr. Andini Dummy',     'andini@dummy.example.com',  '080000000002'),
    (3, 2, 'dummy-dokter-002', 'dr. Budi Dummy',       'budi@dummy.example.com',    '080000000003'),
    (4, 2, 'dummy-dokter-003', 'dr. Citra Dummy',      'citra@dummy.example.com',   '080000000004'),
    (5, 2, 'dummy-dokter-004', 'dr. Dimas Dummy',      'dimas@dummy.example.com',   '080000000005');

INSERT IGNORE INTO users (id, role_id, firebase_uid, name, email, phone,
                   nik, birth_date, gender, blood_type, allergies) VALUES
    (6, 3, 'dummy-pasien-001', 'Pasien Dummy Satu', 'pasien1@dummy.example.com',
     '080000000006', '3201000000000001', '1995-05-17', 'perempuan', 'O', 'Tidak ada'),
    (7, 3, 'dummy-pasien-002', 'Pasien Dummy Dua', 'pasien2@dummy.example.com',
     '080000000007', '3201000000000002', '1990-11-02', 'laki_laki', 'A', 'Penisilin (dummy)'),
    (8, 3, 'dummy-pasien-003', 'Pasien Dummy Tiga', 'pasien3@dummy.example.com',
     '080000000008', '3201000000000003', '2001-01-25', 'perempuan', 'B', NULL);

INSERT IGNORE INTO doctors (id, user_id, specialization_id, license_number, bio, consultation_fee) VALUES
    (1, 2, 1, 'SIP-DUMMY-001', 'Dokter umum dummy untuk demo.',        75000),
    (2, 3, 2, 'SIP-DUMMY-002', 'Dokter anak dummy untuk demo.',        100000),
    (3, 4, 3, 'SIP-DUMMY-003', 'Dokter penyakit dalam dummy.',         150000),
    (4, 5, 5, 'SIP-DUMMY-004', 'Dokter gigi dummy untuk demo.',        90000);

-- Jadwal berulang: day_of_week ISO 1=Senin ... 7=Minggu.
INSERT IGNORE INTO doctor_schedules (id, doctor_id, day_of_week, start_time, end_time, quota) VALUES
    (1, 1, 1, '09:00', '12:00', 10),  -- dr. Andini, Senin
    (2, 1, 3, '09:00', '12:00', 10),  -- dr. Andini, Rabu
    (3, 1, 5, '13:00', '16:00', 8),   -- dr. Andini, Jumat
    (4, 2, 2, '08:00', '11:00', 12),  -- dr. Budi, Selasa
    (5, 2, 4, '08:00', '11:00', 12),  -- dr. Budi, Kamis
    (6, 3, 1, '10:00', '14:00', 6),   -- dr. Citra, Senin
    (7, 3, 3, '10:00', '14:00', 6),   -- dr. Citra, Rabu
    (8, 4, 6, '09:00', '13:00', 10);  -- dr. Dimas, Sabtu

-- Insert id eksplisit otomatis menaikkan AUTO_INCREMENT di MySQL/MariaDB;
-- baris berikut memastikan nilai berikutnya tidak bentrok bila seed diulang.
ALTER TABLE roles AUTO_INCREMENT = 4;
ALTER TABLE users AUTO_INCREMENT = 9;
ALTER TABLE specializations AUTO_INCREMENT = 7;
ALTER TABLE doctors AUTO_INCREMENT = 5;
ALTER TABLE doctor_schedules AUTO_INCREMENT = 9;
