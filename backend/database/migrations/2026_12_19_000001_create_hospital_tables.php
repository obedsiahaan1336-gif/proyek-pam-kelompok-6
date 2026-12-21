<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Tabel rumah sakit sesuai database/schema.sql.
 *
 * Database utama proyek adalah MySQL 8 (kompatibel MariaDB XAMPP sejauh
 * fitur yang dipakai). MySQL tidak punya partial unique index, jadi jaminan
 * unik bersyarat memakai generated column + unique index. Migration MySQL
 * juga memasang CHECK, fungsi sisa_kuota(), trigger validasi, dan view.
 * SQLite hanya untuk test otomatis cepat: partial index dipertahankan,
 * fungsi/trigger MySQL dilewati, aturan ditegakkan juga di lapisan API.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('hospital_profile', function (Blueprint $table) {
            $table->smallInteger('id')->primary(); // selalu 1 (satu rumah sakit)
            $table->string('name', 100);
            $table->text('address');
            $table->decimal('latitude', 10, 7);
            $table->decimal('longitude', 10, 7);
            $table->string('phone', 20)->nullable();
            $table->string('email', 150)->nullable();
            $table->text('description')->nullable();
            $table->timestampTz('updated_at')->nullable();
        });

        Schema::create('specializations', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100)->unique();
            $table->text('description')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestampsTz();
        });

        Schema::create('doctors', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained('users');
            $table->foreignId('specialization_id')->constrained('specializations');
            $table->string('license_number', 50)->nullable()->unique();
            $table->text('bio')->nullable();
            $table->decimal('consultation_fee', 12, 2)->default(0);
            $table->text('photo_url')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestampsTz();
            $table->index('specialization_id');
        });

        Schema::create('doctor_schedules', function (Blueprint $table) {
            $table->id();
            $table->foreignId('doctor_id')->constrained('doctors')->cascadeOnDelete();
            $table->smallInteger('day_of_week'); // ISO 1=Senin .. 7=Minggu
            $table->time('start_time');
            $table->time('end_time');
            $table->integer('quota');
            $table->boolean('is_active')->default(true);
            $table->timestampsTz();
            $table->unique(['doctor_id', 'day_of_week', 'start_time', 'end_time'], 'doctor_schedules_unique'); // nama bawaan Laravel >64 char di MySQL
            $table->index(['doctor_id', 'day_of_week']);
        });

        Schema::create('bookings', function (Blueprint $table) {
            $table->id();
            $table->string('booking_code', 30)->unique();
            $table->foreignId('patient_id')->constrained('users');
            $table->foreignId('doctor_id')->constrained('doctors');
            $table->foreignId('schedule_id')->constrained('doctor_schedules');
            $table->date('appointment_date');
            $table->text('complaint')->nullable();
            $table->string('status', 25)->default('menunggu_pembayaran');
            $table->integer('queue_number')->nullable();
            $table->timestampTz('payment_deadline')->nullable();
            $table->timestampTz('confirmed_at')->nullable();
            $table->timestampTz('cancelled_at')->nullable();
            $table->text('cancellation_reason')->nullable();
            $table->foreignId('rescheduled_from_id')->nullable()->constrained('bookings');
            if (DB::getDriverName() === 'mysql') {
                // Pengganti partial unique index PostgreSQL/SQLite.
                $table->string('active_unique_key', 100)->nullable()
                    ->storedAs("CASE WHEN status NOT IN ('dibatalkan', 'ditolak') THEN CONCAT(patient_id, '#', schedule_id, '#', appointment_date) ELSE NULL END");
                $table->string('queue_unique_key', 100)->nullable()
                    ->storedAs("CASE WHEN queue_number IS NOT NULL THEN CONCAT(doctor_id, '#', appointment_date, '#', queue_number) ELSE NULL END");
            }
            $table->timestampsTz();
            $table->index(['patient_id', 'appointment_date']);
            $table->index(['doctor_id', 'appointment_date', 'status']);
            $table->index(['schedule_id', 'appointment_date', 'status']);
        });

        Schema::create('payments', function (Blueprint $table) {
            $table->id();
            $table->foreignId('booking_id')->constrained('bookings'); // tanpa cascade: generated unique key bergantung booking_id
            $table->decimal('amount', 12, 2);
            $table->string('method', 20)->default('transfer');
            $table->string('bank_name', 50)->nullable();
            $table->string('sender_name', 100)->nullable();
            $table->text('proof_file_path')->nullable();
            $table->string('status', 20)->default('menunggu_verifikasi');
            $table->text('rejection_note')->nullable();
            $table->foreignId('verified_by')->nullable()->constrained('users');
            $table->timestampTz('verified_at')->nullable();
            if (DB::getDriverName() === 'mysql') {
                $table->unsignedBigInteger('pending_unique_key')->nullable()
                    ->storedAs("CASE WHEN status = 'menunggu_verifikasi' THEN booking_id ELSE NULL END");
                $table->unsignedBigInteger('approved_unique_key')->nullable()
                    ->storedAs("CASE WHEN status = 'disetujui' THEN booking_id ELSE NULL END");
            }
            $table->timestampsTz();
            $table->index(['booking_id', 'status']);
        });

        Schema::create('medical_records', function (Blueprint $table) {
            $table->id();
            $table->foreignId('booking_id')->unique()->constrained('bookings')->cascadeOnDelete();
            $table->foreignId('doctor_id')->constrained('doctors');
            $table->text('diagnosis')->nullable();
            $table->text('treatment')->nullable();
            $table->text('prescription')->nullable();
            $table->text('notes')->nullable();
            $table->timestampsTz();
        });

        Schema::create('reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('booking_id')->unique()->constrained('bookings')->cascadeOnDelete();
            $table->foreignId('patient_id')->constrained('users');
            $table->foreignId('doctor_id')->constrained('doctors');
            $table->smallInteger('rating');
            $table->text('comment')->nullable();
            $table->timestampsTz();
            $table->index('doctor_id');
        });

        Schema::create('fcm_tokens', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('token', 512)->unique(); // TEXT tidak bisa di-unique-index MySQL
            $table->string('platform', 20)->nullable();
            $table->timestampTz('last_seen_at')->nullable();
            $table->timestampTz('created_at')->nullable();
        });

        if (DB::getDriverName() === 'mysql') {
            DB::statement('CREATE UNIQUE INDEX uq_booking_aktif_pasien ON bookings (active_unique_key)');
            DB::statement('CREATE UNIQUE INDEX uq_antrean_dokter_tanggal ON bookings (queue_unique_key)');
            DB::statement('CREATE UNIQUE INDEX uq_payment_pending ON payments (pending_unique_key)');
            DB::statement('CREATE UNIQUE INDEX uq_payment_approved ON payments (approved_unique_key)');
            $this->mysqlExtras();
        } else {
            // SQLite (test saja) mendukung partial unique index.
            DB::statement("CREATE UNIQUE INDEX uq_booking_aktif_pasien ON bookings (patient_id, schedule_id, appointment_date) WHERE status NOT IN ('dibatalkan', 'ditolak')");
            DB::statement('CREATE UNIQUE INDEX uq_antrean_dokter_tanggal ON bookings (doctor_id, appointment_date, queue_number) WHERE queue_number IS NOT NULL');
            DB::statement("CREATE UNIQUE INDEX uq_payment_pending ON payments (booking_id) WHERE status = 'menunggu_verifikasi'");
            DB::statement("CREATE UNIQUE INDEX uq_payment_approved ON payments (booking_id) WHERE status = 'disetujui'");
        }
    }

    private function mysqlExtras(): void
    {
        $statements = [
            'ALTER TABLE hospital_profile ADD CONSTRAINT hospital_profile_id_check CHECK (id = 1)',
            'ALTER TABLE hospital_profile ADD CONSTRAINT hospital_profile_lat_check CHECK (latitude BETWEEN -90 AND 90)',
            'ALTER TABLE hospital_profile ADD CONSTRAINT hospital_profile_lng_check CHECK (longitude BETWEEN -180 AND 180)',
            'ALTER TABLE doctors ADD CONSTRAINT doctors_fee_check CHECK (consultation_fee >= 0)',
            'ALTER TABLE doctor_schedules ADD CONSTRAINT schedules_day_check CHECK (day_of_week BETWEEN 1 AND 7)',
            'ALTER TABLE doctor_schedules ADD CONSTRAINT schedules_time_check CHECK (end_time > start_time)',
            'ALTER TABLE doctor_schedules ADD CONSTRAINT schedules_quota_check CHECK (quota > 0)',
            "ALTER TABLE bookings ADD CONSTRAINT bookings_status_check CHECK (status IN ('menunggu_pembayaran','menunggu_verifikasi','terkonfirmasi','diperiksa','selesai','ditolak','dibatalkan'))",
            'ALTER TABLE bookings ADD CONSTRAINT bookings_queue_check CHECK (queue_number IS NULL OR queue_number > 0)',
            "ALTER TABLE bookings ADD CONSTRAINT bookings_cancelled_check CHECK (status <> 'dibatalkan' OR cancelled_at IS NOT NULL)",
            "ALTER TABLE bookings ADD CONSTRAINT bookings_confirmed_queue_check CHECK (status NOT IN ('terkonfirmasi','diperiksa','selesai') OR queue_number IS NOT NULL)",
            'ALTER TABLE payments ADD CONSTRAINT payments_amount_check CHECK (amount >= 0)',
            "ALTER TABLE payments ADD CONSTRAINT payments_method_check CHECK (method IN ('transfer','gateway_sandbox'))",
            "ALTER TABLE payments ADD CONSTRAINT payments_status_check CHECK (status IN ('menunggu_verifikasi','disetujui','ditolak'))",
            "ALTER TABLE payments ADD CONSTRAINT payments_rejection_check CHECK (status <> 'ditolak' OR rejection_note IS NOT NULL)",
            "ALTER TABLE payments ADD CONSTRAINT payments_verified_check CHECK (status = 'menunggu_verifikasi' OR (verified_by IS NOT NULL AND verified_at IS NOT NULL))",
            'ALTER TABLE reviews ADD CONSTRAINT reviews_rating_check CHECK (rating BETWEEN 1 AND 5)',
            "ALTER TABLE fcm_tokens ADD CONSTRAINT fcm_tokens_platform_check CHECK (platform IS NULL OR platform IN ('android','ios','web'))",
        ];
        foreach ($statements as $sql) {
            DB::statement($sql);
        }

        // migrate:fresh menghapus tabel/view tetapi bukan stored function.
        DB::statement('DROP FUNCTION IF EXISTS sisa_kuota');
        DB::unprepared(<<<'SQL'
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
END
SQL);

        // Badan trigger booking dipakai untuk INSERT dan UPDATE (MySQL tidak
        // mendukung satu trigger untuk dua event / UPDATE OF kolom).
        $bookingBody = <<<'SQL'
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
END
SQL;
        DB::unprepared("CREATE TRIGGER trg_validasi_booking_insert BEFORE INSERT ON bookings FOR EACH ROW {$bookingBody}");
        DB::unprepared("CREATE TRIGGER trg_validasi_booking_update BEFORE UPDATE ON bookings FOR EACH ROW {$bookingBody}");

        $doctorBody = <<<'SQL'
BEGIN
    DECLARE v_role_code VARCHAR(20);
    SELECT r.code INTO v_role_code
    FROM users u JOIN roles r ON r.id = u.role_id
    WHERE u.id = NEW.user_id;
    IF v_role_code IS NULL OR v_role_code <> 'dokter' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'user_id bukan pengguna berperan dokter';
    END IF;
    SET NEW.updated_at = NOW();
END
SQL;
        DB::unprepared("CREATE TRIGGER trg_validasi_dokter_insert BEFORE INSERT ON doctors FOR EACH ROW {$doctorBody}");
        DB::unprepared("CREATE TRIGGER trg_validasi_dokter_update BEFORE UPDATE ON doctors FOR EACH ROW {$doctorBody}");

        $recordBody = <<<'SQL'
BEGIN
    IF NOT EXISTS (SELECT 1 FROM bookings
                   WHERE id = NEW.booking_id AND doctor_id = NEW.doctor_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'dokter bukan dokter pada booking tersebut';
    END IF;
    SET NEW.updated_at = NOW();
END
SQL;
        DB::unprepared("CREATE TRIGGER trg_validasi_rekam_medis_insert BEFORE INSERT ON medical_records FOR EACH ROW {$recordBody}");
        DB::unprepared("CREATE TRIGGER trg_validasi_rekam_medis_update BEFORE UPDATE ON medical_records FOR EACH ROW {$recordBody}");

        $reviewBody = <<<'SQL'
BEGIN
    IF NOT EXISTS (SELECT 1 FROM bookings
                   WHERE id = NEW.booking_id
                     AND patient_id = NEW.patient_id
                     AND doctor_id = NEW.doctor_id
                     AND status = 'selesai') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ulasan hanya boleh untuk booking selesai milik pasien dan dokter yang sesuai';
    END IF;
    SET NEW.updated_at = NOW();
END
SQL;
        DB::unprepared("CREATE TRIGGER trg_validasi_ulasan_insert BEFORE INSERT ON reviews FOR EACH ROW {$reviewBody}");
        DB::unprepared("CREATE TRIGGER trg_validasi_ulasan_update BEFORE UPDATE ON reviews FOR EACH ROW {$reviewBody}");

        DB::statement('DROP VIEW IF EXISTS v_booking_detail');
        DB::statement(<<<'SQL'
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
JOIN doctor_schedules s ON s.id = b.schedule_id
SQL);
    }

    public function down(): void
    {
        if (DB::getDriverName() === 'mysql') {
            DB::statement('DROP VIEW IF EXISTS v_booking_detail');
            foreach ([
                'trg_validasi_ulasan_update', 'trg_validasi_ulasan_insert',
                'trg_validasi_rekam_medis_update', 'trg_validasi_rekam_medis_insert',
                'trg_validasi_dokter_update', 'trg_validasi_dokter_insert',
                'trg_validasi_booking_update', 'trg_validasi_booking_insert',
            ] as $trigger) {
                DB::statement("DROP TRIGGER IF EXISTS {$trigger}");
            }
            DB::statement('DROP FUNCTION IF EXISTS sisa_kuota');
        }

        Schema::dropIfExists('fcm_tokens');
        Schema::dropIfExists('reviews');
        Schema::dropIfExists('medical_records');
        Schema::dropIfExists('payments');
        Schema::dropIfExists('bookings');
        Schema::dropIfExists('doctor_schedules');
        Schema::dropIfExists('doctors');
        Schema::dropIfExists('specializations');
        Schema::dropIfExists('hospital_profile');
    }
};
