-- ============================================================================
-- Tugas Besar PAM Kelompok 6 — Studi Kasus III: Aplikasi Kesehatan
-- Rumah Sakit Aman dan Damai (fiktif)
-- Skema MySQL 8 (fitur yang dipakai juga kompatibel MariaDB XAMPP).
-- Dapat dijalankan dari database kosong, contoh:
--   mysql -u root -p pam_kelompok6 < database/schema.sql
--   mysql -u root -p pam_kelompok6 < database/seed_dummy.sql
--
-- Catatan desain:
-- * doctor_schedules adalah jadwal praktik BERULANG per hari dalam seminggu
--   (day_of_week ISO: 1=Senin ... 7=Minggu) beserta kuota per sesi.
-- * bookings.appointment_date adalah tanggal kunjungan tertentu.
-- * Sisa kuota satu tanggal = kuota jadwal dikurangi booking jadwal+tanggal
--   itu yang statusnya memakai kuota. Booking ditolak/dibatalkan bebas kuota.
-- * MySQL tidak punya partial unique index. Jaminan unik bersyarat memakai
--   generated column (NULL bila syarat tidak berlaku) + unique index:
--   booking aktif pasien, nomor antrean, pembayaran pending, pembayaran
--   disetujui. Di MySQL, NULL tidak dianggap sama dalam unique index.
--   Karena generated column payments bergantung pada booking_id, FK payments
--   ke bookings tidak memakai ON DELETE CASCADE (riwayat bayar tidak ikut
--   terhapus diam-diam).
-- * API mengunci baris jadwal (SELECT ... FOR UPDATE) dalam transaksi saat
--   booking; trigger di bawah menegakkan validasi yang sama di database.
-- ============================================================================

SET NAMES utf8mb4;
SET time_zone = '+07:00';

CREATE TABLE roles (
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code       VARCHAR(20) NOT NULL,
    name       VARCHAR(50) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY roles_code_unique (code),
    CONSTRAINT roles_code_check CHECK (code IN ('admin', 'dokter', 'pasien'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE users (
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    role_id      BIGINT UNSIGNED NOT NULL,
    firebase_uid VARCHAR(128) NULL,
    name         VARCHAR(100) NOT NULL,
    email        VARCHAR(150) NOT NULL,
    phone        VARCHAR(20) NULL,
    -- Data profil pasien (F02); kosong untuk admin/dokter.
    nik          CHAR(16) NULL,
    birth_date   DATE NULL,
    gender       VARCHAR(10) NULL,
    blood_type   VARCHAR(3) NULL,
    allergies    TEXT NULL,
    photo_url    TEXT NULL,
    is_active    TINYINT(1) NOT NULL DEFAULT 1,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY users_firebase_uid_unique (firebase_uid),
    UNIQUE KEY users_email_unique (email),
    UNIQUE KEY users_nik_unique (nik),
    KEY idx_users_role (role_id),
    CONSTRAINT users_role_id_foreign FOREIGN KEY (role_id) REFERENCES roles (id),
    CONSTRAINT users_nik_check CHECK (nik IS NULL OR nik REGEXP '^[0-9]{16}$'),
    CONSTRAINT users_gender_check CHECK (gender IS NULL OR gender IN ('laki_laki', 'perempuan')),
    CONSTRAINT users_blood_type_check CHECK (blood_type IS NULL OR blood_type IN ('A', 'B', 'AB', 'O'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Profil satu rumah sakit yang tetap (F03: disiapkan lewat seeder).
CREATE TABLE hospital_profile (
    id          SMALLINT NOT NULL,
    name        VARCHAR(100) NOT NULL,
    address     TEXT NOT NULL,
    latitude    DECIMAL(10, 7) NOT NULL,
    longitude   DECIMAL(10, 7) NOT NULL,
    phone       VARCHAR(20) NULL,
    email       VARCHAR(150) NULL,
    description TEXT NULL,
    updated_at  TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    CONSTRAINT hospital_profile_id_check CHECK (id = 1),
    CONSTRAINT hospital_profile_lat_check CHECK (latitude BETWEEN -90 AND 90),
    CONSTRAINT hospital_profile_lng_check CHECK (longitude BETWEEN -180 AND 180)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE specializations (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL,
    description TEXT NULL,
    is_active   TINYINT(1) NOT NULL DEFAULT 1,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY specializations_name_unique (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE doctors (
    id                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id           BIGINT UNSIGNED NOT NULL,
    specialization_id BIGINT UNSIGNED NOT NULL,
    license_number    VARCHAR(50) NULL,
    bio               TEXT NULL,
    consultation_fee  DECIMAL(12, 2) NOT NULL DEFAULT 0,
    photo_url         TEXT NULL,
    is_active         TINYINT(1) NOT NULL DEFAULT 1,
    created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY doctors_user_id_unique (user_id),
    UNIQUE KEY doctors_license_number_unique (license_number),
    KEY idx_doctors_specialization (specialization_id),
    CONSTRAINT doctors_user_id_foreign FOREIGN KEY (user_id) REFERENCES users (id),
    CONSTRAINT doctors_specialization_id_foreign FOREIGN KEY (specialization_id) REFERENCES specializations (id),
    CONSTRAINT doctors_fee_check CHECK (consultation_fee >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE doctor_schedules (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    doctor_id   BIGINT UNSIGNED NOT NULL,
    day_of_week SMALLINT NOT NULL,
    start_time  TIME NOT NULL,
    end_time    TIME NOT NULL,
    quota       INT NOT NULL,
    is_active   TINYINT(1) NOT NULL DEFAULT 1,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY doctor_schedules_unique (doctor_id, day_of_week, start_time, end_time),
    KEY idx_schedules_doctor_day (doctor_id, day_of_week),
    CONSTRAINT doctor_schedules_doctor_id_foreign FOREIGN KEY (doctor_id) REFERENCES doctors (id) ON DELETE CASCADE,
    CONSTRAINT schedules_day_check CHECK (day_of_week BETWEEN 1 AND 7),
    CONSTRAINT schedules_time_check CHECK (end_time > start_time),
    CONSTRAINT schedules_quota_check CHECK (quota > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE bookings (
    id                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    booking_code        VARCHAR(30) NOT NULL,
    patient_id          BIGINT UNSIGNED NOT NULL,
    doctor_id           BIGINT UNSIGNED NOT NULL,
    schedule_id         BIGINT UNSIGNED NOT NULL,
    appointment_date    DATE NOT NULL,
    complaint           TEXT NULL,
    status              VARCHAR(25) NOT NULL DEFAULT 'menunggu_pembayaran',
    queue_number        INT NULL,
    payment_deadline    TIMESTAMP NULL DEFAULT NULL,
    confirmed_at        TIMESTAMP NULL DEFAULT NULL,
    cancelled_at        TIMESTAMP NULL DEFAULT NULL,
    cancellation_reason TEXT NULL,
    rescheduled_from_id BIGINT UNSIGNED NULL,
    -- Generated column pengganti partial unique index (lihat catatan atas).
    active_unique_key   VARCHAR(100) GENERATED ALWAYS AS (
        CASE WHEN status NOT IN ('dibatalkan', 'ditolak')
             THEN CONCAT(patient_id, '#', schedule_id, '#', appointment_date)
             ELSE NULL END) STORED,
    queue_unique_key    VARCHAR(100) GENERATED ALWAYS AS (
        CASE WHEN queue_number IS NOT NULL
             THEN CONCAT(doctor_id, '#', appointment_date, '#', queue_number)
             ELSE NULL END) STORED,
    created_at          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY bookings_booking_code_unique (booking_code),
    UNIQUE KEY uq_booking_aktif_pasien (active_unique_key),
    UNIQUE KEY uq_antrean_dokter_tanggal (queue_unique_key),
    KEY idx_bookings_patient_date (patient_id, appointment_date),
    KEY idx_bookings_doctor_date (doctor_id, appointment_date, status),
    KEY idx_bookings_schedule_date (schedule_id, appointment_date, status),
    CONSTRAINT bookings_patient_id_foreign FOREIGN KEY (patient_id) REFERENCES users (id),
    CONSTRAINT bookings_doctor_id_foreign FOREIGN KEY (doctor_id) REFERENCES doctors (id),
    CONSTRAINT bookings_schedule_id_foreign FOREIGN KEY (schedule_id) REFERENCES doctor_schedules (id),
    CONSTRAINT bookings_rescheduled_from_id_foreign FOREIGN KEY (rescheduled_from_id) REFERENCES bookings (id),
    CONSTRAINT bookings_status_check CHECK (status IN (
        'menunggu_pembayaran', 'menunggu_verifikasi', 'terkonfirmasi',
        'diperiksa', 'selesai', 'ditolak', 'dibatalkan')),
    CONSTRAINT bookings_queue_check CHECK (queue_number IS NULL OR queue_number > 0),
    CONSTRAINT bookings_cancelled_check CHECK (status <> 'dibatalkan' OR cancelled_at IS NOT NULL),
    CONSTRAINT bookings_confirmed_queue_check CHECK (
        status NOT IN ('terkonfirmasi', 'diperiksa', 'selesai') OR queue_number IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE payments (
    id                 BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    booking_id         BIGINT UNSIGNED NOT NULL,
    amount             DECIMAL(12, 2) NOT NULL,
    method             VARCHAR(20) NOT NULL DEFAULT 'transfer',
    bank_name          VARCHAR(50) NULL,
    sender_name        VARCHAR(100) NULL,
    proof_file_path    TEXT NULL,
    status             VARCHAR(20) NOT NULL DEFAULT 'menunggu_verifikasi',
    rejection_note     TEXT NULL,
    verified_by        BIGINT UNSIGNED NULL,
    verified_at        TIMESTAMP NULL DEFAULT NULL,
    pending_unique_key BIGINT UNSIGNED GENERATED ALWAYS AS (
        CASE WHEN status = 'menunggu_verifikasi' THEN booking_id ELSE NULL END) STORED,
    approved_unique_key BIGINT UNSIGNED GENERATED ALWAYS AS (
        CASE WHEN status = 'disetujui' THEN booking_id ELSE NULL END) STORED,
    created_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_payment_pending (pending_unique_key),
    UNIQUE KEY uq_payment_approved (approved_unique_key),
    KEY idx_payments_booking (booking_id, status),
    CONSTRAINT payments_booking_id_foreign FOREIGN KEY (booking_id) REFERENCES bookings (id),
    CONSTRAINT payments_verified_by_foreign FOREIGN KEY (verified_by) REFERENCES users (id),
    CONSTRAINT payments_amount_check CHECK (amount >= 0),
    CONSTRAINT payments_method_check CHECK (method IN ('transfer', 'gateway_sandbox')),
    CONSTRAINT payments_status_check CHECK (status IN ('menunggu_verifikasi', 'disetujui', 'ditolak')),
    CONSTRAINT payments_rejection_check CHECK (status <> 'ditolak' OR rejection_note IS NOT NULL),
    CONSTRAINT payments_verified_check CHECK (
        status = 'menunggu_verifikasi' OR (verified_by IS NOT NULL AND verified_at IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE medical_records (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    booking_id  BIGINT UNSIGNED NOT NULL,
    doctor_id   BIGINT UNSIGNED NOT NULL,
    diagnosis   TEXT NULL,
    treatment   TEXT NULL,
    prescription TEXT NULL,
    notes       TEXT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY medical_records_booking_id_unique (booking_id),
    CONSTRAINT medical_records_booking_id_foreign FOREIGN KEY (booking_id) REFERENCES bookings (id) ON DELETE CASCADE,
    CONSTRAINT medical_records_doctor_id_foreign FOREIGN KEY (doctor_id) REFERENCES doctors (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE reviews (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    booking_id  BIGINT UNSIGNED NOT NULL,
    patient_id  BIGINT UNSIGNED NOT NULL,
    doctor_id   BIGINT UNSIGNED NOT NULL,
    rating      SMALLINT NOT NULL,
    comment     TEXT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY reviews_booking_id_unique (booking_id),
    KEY idx_reviews_doctor (doctor_id),
    CONSTRAINT reviews_booking_id_foreign FOREIGN KEY (booking_id) REFERENCES bookings (id) ON DELETE CASCADE,
    CONSTRAINT reviews_patient_id_foreign FOREIGN KEY (patient_id) REFERENCES users (id),
    CONSTRAINT reviews_doctor_id_foreign FOREIGN KEY (doctor_id) REFERENCES doctors (id),
    CONSTRAINT reviews_rating_check CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Token FCM untuk F15 (opsional). VARCHAR(512): TEXT tidak bisa di-unique-index.
CREATE TABLE fcm_tokens (
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id      BIGINT UNSIGNED NOT NULL,
    token        VARCHAR(512) NOT NULL,
    platform     VARCHAR(20) NULL,
    last_seen_at TIMESTAMP NULL DEFAULT NULL,
    created_at   TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY fcm_tokens_token_unique (token),
    CONSTRAINT fcm_tokens_user_id_foreign FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fcm_tokens_platform_check CHECK (platform IS NULL OR platform IN ('android', 'ios', 'web'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Fungsi sisa kuota, trigger validasi, dan view detail booking.
-- ---------------------------------------------------------------------------
DROP FUNCTION IF EXISTS sisa_kuota;

DELIMITER $$

CREATE FUNCTION sisa_kuota(p_schedule_id BIGINT, p_date DATE)
RETURNS INT NOT DETERMINISTIC READS SQL DATA
BEGIN
    DECLARE v_sisa INT;
    SELECT s.quota - COUNT(b.id) INTO v_sisa
    FROM doctor_schedules s
    LEFT JOIN bookings b
           ON b.schedule_id = s.id
          AND b.appointment_date = p_date
          AND b.status IN ('menunggu_pembayaran', 'menunggu_verifikasi',
                           'terkonfirmasi', 'diperiksa', 'selesai')
    WHERE s.id = p_schedule_id
    GROUP BY s.quota;
    RETURN v_sisa;
END$$

-- CHECK MySQL tidak boleh memakai CURDATE(), jadi birth_date divalidasi di sini.
CREATE TRIGGER trg_validasi_user_insert BEFORE INSERT ON users FOR EACH ROW
BEGIN
    IF NEW.birth_date IS NOT NULL AND NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'birth_date tidak boleh di masa depan';
    END IF;
END$$

CREATE TRIGGER trg_validasi_user_update BEFORE UPDATE ON users FOR EACH ROW
BEGIN
    IF NEW.birth_date IS NOT NULL AND NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'birth_date tidak boleh di masa depan';
    END IF;
END$$

CREATE TRIGGER trg_validasi_booking_insert BEFORE INSERT ON bookings FOR EACH ROW
BEGIN
    DECLARE v_role_code VARCHAR(20);
    DECLARE v_quota INT;
    DECLARE v_day_of_week SMALLINT;
    DECLARE v_terpakai INT;
    SELECT r.code INTO v_role_code
    FROM users u JOIN roles r ON r.id = u.role_id
    WHERE u.id = NEW.patient_id;
    IF v_role_code IS NULL OR v_role_code <> 'pasien' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'patient_id bukan pengguna berperan pasien';
    END IF;
    SELECT quota, day_of_week INTO v_quota, v_day_of_week
    FROM doctor_schedules
    WHERE id = NEW.schedule_id AND doctor_id = NEW.doctor_id;
    IF v_quota IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'jadwal bukan milik dokter yang dipilih';
    END IF;
    IF WEEKDAY(NEW.appointment_date) + 1 <> v_day_of_week THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'tanggal kunjungan tidak cocok dengan hari jadwal';
    END IF;
    IF NEW.status IN ('menunggu_pembayaran', 'menunggu_verifikasi',
                      'terkonfirmasi', 'diperiksa', 'selesai') THEN
        SELECT COUNT(*) INTO v_terpakai
        FROM bookings b
        WHERE b.schedule_id = NEW.schedule_id
          AND b.appointment_date = NEW.appointment_date
          AND b.id <> COALESCE(NEW.id, 0)
          AND b.status IN ('menunggu_pembayaran', 'menunggu_verifikasi',
                           'terkonfirmasi', 'diperiksa', 'selesai');
        IF v_terpakai >= v_quota THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'kuota jadwal pada tanggal tersebut sudah penuh';
        END IF;
    END IF;
    SET NEW.updated_at = NOW();
END$$

CREATE TRIGGER trg_validasi_booking_update BEFORE UPDATE ON bookings FOR EACH ROW
BEGIN
    DECLARE v_role_code VARCHAR(20);
    DECLARE v_quota INT;
    DECLARE v_day_of_week SMALLINT;
    DECLARE v_terpakai INT;
    SELECT r.code INTO v_role_code
    FROM users u JOIN roles r ON r.id = u.role_id
    WHERE u.id = NEW.patient_id;
    IF v_role_code IS NULL OR v_role_code <> 'pasien' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'patient_id bukan pengguna berperan pasien';
    END IF;
    SELECT quota, day_of_week INTO v_quota, v_day_of_week
    FROM doctor_schedules
    WHERE id = NEW.schedule_id AND doctor_id = NEW.doctor_id;
    IF v_quota IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'jadwal bukan milik dokter yang dipilih';
    END IF;
    IF WEEKDAY(NEW.appointment_date) + 1 <> v_day_of_week THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'tanggal kunjungan tidak cocok dengan hari jadwal';
    END IF;
    IF NEW.status IN ('menunggu_pembayaran', 'menunggu_verifikasi',
                      'terkonfirmasi', 'diperiksa', 'selesai') THEN
        SELECT COUNT(*) INTO v_terpakai
        FROM bookings b
        WHERE b.schedule_id = NEW.schedule_id
          AND b.appointment_date = NEW.appointment_date
          AND b.id <> COALESCE(NEW.id, 0)
          AND b.status IN ('menunggu_pembayaran', 'menunggu_verifikasi',
                           'terkonfirmasi', 'diperiksa', 'selesai');
        IF v_terpakai >= v_quota THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'kuota jadwal pada tanggal tersebut sudah penuh';
        END IF;
    END IF;
    SET NEW.updated_at = NOW();
END$$

CREATE TRIGGER trg_validasi_dokter_insert BEFORE INSERT ON doctors FOR EACH ROW
BEGIN
    DECLARE v_role_code VARCHAR(20);
    SELECT r.code INTO v_role_code
    FROM users u JOIN roles r ON r.id = u.role_id
    WHERE u.id = NEW.user_id;
    IF v_role_code IS NULL OR v_role_code <> 'dokter' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'user_id bukan pengguna berperan dokter';
    END IF;
    SET NEW.updated_at = NOW();
END$$

CREATE TRIGGER trg_validasi_dokter_update BEFORE UPDATE ON doctors FOR EACH ROW
BEGIN
    DECLARE v_role_code VARCHAR(20);
    SELECT r.code INTO v_role_code
    FROM users u JOIN roles r ON r.id = u.role_id
    WHERE u.id = NEW.user_id;
    IF v_role_code IS NULL OR v_role_code <> 'dokter' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'user_id bukan pengguna berperan dokter';
    END IF;
    SET NEW.updated_at = NOW();
END$$

CREATE TRIGGER trg_validasi_rekam_medis_insert BEFORE INSERT ON medical_records FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM bookings
                   WHERE id = NEW.booking_id AND doctor_id = NEW.doctor_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'dokter bukan dokter pada booking tersebut';
    END IF;
    SET NEW.updated_at = NOW();
END$$

CREATE TRIGGER trg_validasi_rekam_medis_update BEFORE UPDATE ON medical_records FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM bookings
                   WHERE id = NEW.booking_id AND doctor_id = NEW.doctor_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'dokter bukan dokter pada booking tersebut';
    END IF;
    SET NEW.updated_at = NOW();
END$$

CREATE TRIGGER trg_validasi_ulasan_insert BEFORE INSERT ON reviews FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM bookings
                   WHERE id = NEW.booking_id
                     AND patient_id = NEW.patient_id
                     AND doctor_id = NEW.doctor_id
                     AND status = 'selesai') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ulasan hanya boleh untuk booking selesai milik pasien dan dokter yang sesuai';
    END IF;
    SET NEW.updated_at = NOW();
END$$

CREATE TRIGGER trg_validasi_ulasan_update BEFORE UPDATE ON reviews FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM bookings
                   WHERE id = NEW.booking_id
                     AND patient_id = NEW.patient_id
                     AND doctor_id = NEW.doctor_id
                     AND status = 'selesai') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ulasan hanya boleh untuk booking selesai milik pasien dan dokter yang sesuai';
    END IF;
    SET NEW.updated_at = NOW();
END$$

DELIMITER ;

DROP VIEW IF EXISTS v_booking_detail;
CREATE VIEW v_booking_detail AS
SELECT
    b.id, b.booking_code, b.appointment_date, b.complaint, b.status,
    b.queue_number, b.payment_deadline, b.confirmed_at, b.cancelled_at,
    b.cancellation_reason, b.rescheduled_from_id, b.created_at, b.updated_at,
    p.id AS patient_id, p.name AS patient_name, p.phone AS patient_phone,
    d.id AS doctor_id, du.name AS doctor_name,
    sp.id AS specialization_id, sp.name AS specialization_name,
    d.consultation_fee,
    s.id AS schedule_id, s.day_of_week, s.start_time, s.end_time, s.quota
FROM bookings b
JOIN users p ON p.id = b.patient_id
JOIN doctors d ON d.id = b.doctor_id
JOIN users du ON du.id = d.user_id
JOIN specializations sp ON sp.id = d.specialization_id
JOIN doctor_schedules s ON s.id = b.schedule_id;
