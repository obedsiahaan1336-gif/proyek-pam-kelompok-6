<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Roles + users sesuai database/schema.sql (tahap fondasi).
 * Tidak ada kolom password: autentikasi memakai Firebase Authentication,
 * database hanya menyimpan firebase_uid.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('roles', function (Blueprint $table) {
            $table->id();
            $table->string('code', 20)->unique(); // admin|dokter|pasien
            $table->string('name', 50);
            $table->timestampsTz();
        });

        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->foreignId('role_id')->constrained('roles');
            $table->string('firebase_uid', 128)->nullable()->unique();
            $table->string('name', 100);
            $table->string('email', 150)->unique();
            $table->string('phone', 20)->nullable();
            // Data profil pasien (F02); kosong untuk admin/dokter.
            $table->char('nik', 16)->nullable()->unique();
            $table->date('birth_date')->nullable();
            $table->string('gender', 10)->nullable(); // laki_laki|perempuan
            $table->string('blood_type', 3)->nullable(); // A|B|AB|O
            $table->text('allergies')->nullable();
            $table->text('photo_url')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestampsTz();
            $table->index('role_id');
        });

        if (DB::getDriverName() === 'mysql') {
            DB::statement("ALTER TABLE roles ADD CONSTRAINT roles_code_check CHECK (code IN ('admin', 'dokter', 'pasien'))");
            DB::statement("ALTER TABLE users ADD CONSTRAINT users_nik_check CHECK (nik IS NULL OR nik REGEXP '^[0-9]{16}$')");
            DB::statement("ALTER TABLE users ADD CONSTRAINT users_gender_check CHECK (gender IS NULL OR gender IN ('laki_laki', 'perempuan'))");
            DB::statement("ALTER TABLE users ADD CONSTRAINT users_blood_type_check CHECK (blood_type IS NULL OR blood_type IN ('A', 'B', 'AB', 'O'))");
            // CHECK MySQL tidak boleh memakai CURDATE(); tanggal lahir
            // divalidasi trigger agar tidak berada di masa depan.
            DB::unprepared(<<<'SQL'
CREATE TRIGGER trg_validasi_user_insert BEFORE INSERT ON users FOR EACH ROW
BEGIN
    IF NEW.birth_date IS NOT NULL AND NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'birth_date tidak boleh di masa depan';
    END IF;
END
SQL);
            DB::unprepared(<<<'SQL'
CREATE TRIGGER trg_validasi_user_update BEFORE UPDATE ON users FOR EACH ROW
BEGIN
    IF NEW.birth_date IS NOT NULL AND NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'birth_date tidak boleh di masa depan';
    END IF;
END
SQL);
        }
    }

    public function down(): void
    {
        if (DB::getDriverName() === 'mysql') {
            DB::statement('DROP TRIGGER IF EXISTS trg_validasi_user_update');
            DB::statement('DROP TRIGGER IF EXISTS trg_validasi_user_insert');
        }
        Schema::dropIfExists('users');
        Schema::dropIfExists('roles');
    }
};
