# Backend — REST API Laravel 13

REST API untuk aplikasi Flutter Rumah Sakit Aman dan Damai, sesuai
`../docs/kontrak-api.md`, database MySQL dari `../database/`.

**Status (19 Desember 2026): scaffold selesai dan alur pertama teruji.**
Laravel Framework 13.48.0, migration + seeder setara skema fondasi,
endpoint health/hospital/specializations/doctors/schedules/booking jalan
dan teruji di MySQL 8.0.46 serta test otomatis (10 tests/42 assertions).
Bukti aktif: `../docs/bukti-uji-mysql.md` (bukti PostgreSQL lama historis).

> **Syarat PHP:** Laravel 13 membutuhkan **PHP >= 8.3**
> (`composer.json`: `"php": "^8.3"`). PHP 8.2 (mis. XAMPP lama) tidak cukup
> dan backend ini tidak diklaim jalan di PHP 8.2. Di laptop obed, PHP 8.6.1 terpasang berdampingan di `D:\php84`
> (XAMPP lama tidak dihapus), Composer 2.9.1 memakainya, dan ekstensi
> Untuk database MySQL, aktifkan ekstensi `pdo_mysql` di `D:\php84\php.ini`
> bila belum (cek `php -m | findstr mysql`).

## Menjalankan di laptop kelompok (Windows)

Prasyarat: PHP >= 8.3 (laptop obed: 8.6.1 di `D:\php84`) dengan ekstensi
`pdo_mysql`, Composer, dan MySQL/MariaDB berjalan. Di laptop obed: nyalakan
**MySQL dari XAMPP Control Panel** (XAMPP lama tidak dihapus), lalu buat
database `pam_kelompok6` lewat phpMyAdmin/DBeaver
(`CREATE DATABASE pam_kelompok6 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`).

```bat
cd backend
composer install
copy .env.example .env
:: .env bawaan: DB_CONNECTION=mysql, port 3306, database pam_kelompok6,
:: username root, password kosong (XAMPP lokal). Sesuaikan DB_PASSWORD
:: bila root MySQL laptopmu berpassword.
php artisan key:generate
php artisan migrate --seed
php artisan serve --host=0.0.0.0 --port=8000
```

Cek: buka `http://localhost:8000/api/v1/health` dan
`http://localhost:8000/api/v1/doctors`.

Untuk mencoba booking dari aplikasi Flutter sebelum Firebase siap, nyalakan
dev auth **hanya di .env lokal**: `DEV_AUTH_ENABLED=true`. Aplikasi mengirim
header `X-Dev-User-Id: 6` (Pasien Dummy Satu). Ini bukan login sungguhan dan
wajib dimatikan/dihapus setelah Firebase Auth (F01) terpasang. Jangan
commit `.env`.

Test otomatis:

```bat
php artisan test
```

## Endpoint tahap ini

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `/api/v1/health` | Status API + database |
| GET | `/api/v1/hospital` | Profil rumah sakit (publik) |
| GET | `/api/v1/specializations` | Poliklinik aktif (publik) |
| GET | `/api/v1/doctors?search=&specialization_id=&day_of_week=` | Cari dokter (F06) |
| GET | `/api/v1/doctors/{id}` | Detail dokter + jadwal mingguan |
| GET | `/api/v1/doctors/{id}/schedules?date=YYYY-MM-DD` | Jadwal tanggal + sisa kuota |
| POST | `/api/v1/bookings` | Buat booking (F07, dev auth sementara) |
| GET | `/api/v1/bookings` | Booking milik pasien (dev auth) |
| GET | `/api/v1/bookings/{id}` | Detail booking milik pasien (dev auth) |

Berikutnya: Firebase Auth (F01), profil pasien (F02), CRUD Admin
(F03–F04), pembayaran + verifikasi (F08–F09), dan seterusnya mengikuti
milestone di `../docs/rencana-proyek.md`.
