# Bukti Uji Scaffold & Alur Vertikal Pertama

> **HISTORIS / SUPERSEDED:** bukti PostgreSQL lama. Database aktif proyek
> sekarang MySQL; bukti aktif ada di `bukti-uji-mysql.md`.

Tanggal: 19 Desember 2026. Tahap: scaffold Laravel + Flutter dan alur
vertikal pertama (beranda pasien → daftar dokter → detail/jadwal + sisa
kuota → form booking → status hasil booking). Login masih placeholder/dev
mode karena Firebase belum ada.

## Tool di mesin kerja popoyo (Ubuntu 24.04 x86_64)

Dipasang lokal/persisten di bawah `~/workspace/tools/` (bukan apt sistem):

| Tool | Versi | Lokasi | Sumber |
|---|---|---|---|
| PHP | 8.3.6 (cli, NTS) | `~/workspace/tools/bin/php` (wrapper), binary di `~/workspace/tools/php83/root/usr/bin/php8.3`, ini di `~/workspace/tools/php83/php.ini` | Paket resmi Ubuntu 24.04 (`php8.3-cli` 8.3.6-0ubuntu0.24.04.14 + ekstensi mbstring/xml/curl/zip/pgsql/sqlite3/bcmath/intl/gd, `libgd3`, `libzip4t64`) diunduh via `apt-get download` lalu diekstrak `dpkg-deb -x` |
| Composer | 2.11.4 | `~/workspace/tools/bin/composer`, phar di `~/workspace/tools/composer/composer.phar` | Installer resmi getcomposer.org, signature SHA-384 diverifikasi cocok sebelum dijalankan |
| Flutter | 3.50.3 stable (Dart 3.14.3) | `~/workspace/tools/flutter/` | Tarball resmi storage.googleapis.com, SHA-256 diverifikasi cocok (`2e33e549...64ce`) |
| PostgreSQL | 16.16 | sistem | Cluster sementara khusus test di port 55432 |

Catatan: karena PHP portable memakai php.ini sendiri, `php artisan serve`
dan `php artisan test` di mesin popoyo perlu `PHP_BINARY=~/workspace/tools/bin/php`
agar proses anak memakai wrapper yang sama. Di laptop kelompok dengan PHP
normal hal ini tidak perlu.

## Tool di laptop obed (Windows) — dari screenshot obed

- Flutter 3.47.3 stable, Dart 3.13.3, Android SDK 36.0.0, Chrome siap,
  3 connected devices. Visual Studio tidak ada, tetapi itu hanya untuk
  aplikasi Windows dan tidak menghalangi Android.
- PHP 8.2.12 dari XAMPP (`C:\xampp\php\php.exe`), Composer 2.9.1.
- **Laravel 13 membutuhkan PHP >= 8.3** (`composer.json` backend: `"php": "^8.3"`),
  jadi PHP 8.2.12 obed belum cukup untuk backend ini. Backend ini tidak
  diklaim kompatibel PHP 8.2.
- Keputusan obed: **upgrade PHP ke 8.4 dan tetap memakai Laravel 13**,
  bukan turun ke Laravel 12 (modul hanya menyarankan Laravel 13, framework
  bebas, jadi Laravel 12 sebenarnya fallback yang sah).
- Cara yang disarankan: PHP 8.4 NTS x64 dipasang berdampingan di `C:\php84`
  agar XAMPP/PHP 8.2 lama tidak dihapus (obed tidak mau XAMPP lamanya
  dihapus), aktifkan ekstensi Laravel + `pdo_pgsql`/`pgsql`, lalu PATH
  `C:\php84` didahulukan dari `C:\xampp\php`.
- Status: **menunggu verifikasi dari obed** — output `php -v`,
  `composer --version`, dan cek `pdo_pgsql` setelah upgrade. Hasil cek
  `pdo_pgsql` sebelum upgrade juga belum dikirim.
- Popoyo tidak dapat mengakses laptop obed secara langsung; scaffold/run
  utama dilakukan obed di laptopnya dengan instruksi di README backend/mobile.

## Backend Laravel 13 (`backend/`)

- Scaffold: `composer create-project laravel/laravel` → Laravel Framework
  **13.48.0**, dipindahkan ke `backend/`.
- `.env.example`: PostgreSQL (`DB_CONNECTION=pgsql`, database
  `pam_kelompok6`), session/cache file, queue sync, `DEV_AUTH_ENABLED=false`,
  placeholder Firebase berkomentar. Tidak ada secret.
- Migration setara `database/schema.sql`: roles+users (tanpa password,
  `firebase_uid`), hospital_profile, specializations, doctors,
  doctor_schedules, bookings, payments, medical_records, reviews,
  fcm_tokens, index parsial (booking aktif, antrean, pembayaran), dan di
  PostgreSQL juga CHECK constraint, fungsi `sisa_kuota()`, 4 trigger
  validasi, serta view `v_booking_detail`. Di SQLite (test otomatis)
  fungsi/trigger PostgreSQL dilewati; aturan ditegakkan lapisan API.
- Seeder setara `database/seed_dummy.sql` (id eksplisit, aman diulang):
  roles 3, users 8, specializations 6, doctors 4, schedules 8,
  hospital_profile 1.
- Model + relasi untuk semua tabel di atas.
- Endpoint tahap ini (`routes/api.php`, prefix `/api/v1`):
  - `GET /health`, `GET /hospital`, `GET /specializations` (publik)
  - `GET /doctors?search=&specialization_id=&day_of_week=`,
    `GET /doctors/{id}`, `GET /doctors/{id}/schedules?date=` + sisa kuota
    (publik, F06)
  - `POST /bookings`, `GET /bookings`, `GET /bookings/{id}` (F07) di balik
    middleware **dev auth sementara** (header `X-Dev-User-Id`, hanya bila
    `DEV_AUTH_ENABLED=true`). Ini bukan Firebase Auth; F01 belum selesai.
- Aturan booking di `BookingService`: dokter/jadwal aktif dan cocok, hari
  tanggal cocok, jam belum lewat, tidak ada booking aktif ganda, kuota
  tersisa, kode `BK-YYYYMMDD-NNNN`, batas bayar 2 jam/sebelum jam praktik.

### Hasil uji backend (nyata, 19 Desember 2026)

1. `php artisan migrate:fresh --seed` di PostgreSQL 16.16 sementara:
   4 migration DONE, seeding selesai. Verifikasi SQL: roles=3, users=8,
   doctors=4, schedules=8, 4 trigger non-internal,
   `sisa_kuota(1,'2026-12-21')` berubah 10 → 9 setelah satu booking,
   `v_booking_detail` berisi booking tersebut.
2. Uji HTTP nyata (`artisan serve` + curl):
   - `GET /health` → `database: connected`
   - `GET /hospital`, `/specializations` (6), `/doctors?day_of_week=1`
     (dr. Andini, dr. Citra), `/doctors/1/schedules?date=2026-12-21`
     (kuota 10, sisa 10)
   - `POST /bookings` pasien dummy 6 → **201**, kode `BK-20261221-0001`,
     status `menunggu_pembayaran`, batas bayar +2 jam
   - Booking duplikat → **400**; hari tidak cocok → **400**; tanpa header
     dev auth → **401**; Admin membuat booking → **403**
   - Sisa kuota setelah booking → 9; `GET /bookings` pasien 6 berisi 1 booking
3. Test otomatis `tests/Feature/ApiFirstFlowTest.php` (6 test):
   - SQLite in-memory: seluruh suite **8 tests, 33 assertions, OK**
     (termasuk 2 test contoh bawaan scaffold)
   - PostgreSQL test database: **6 tests, 31 assertions, OK**
   - Mencakup health/hospital/spesialisasi, dokter + sisa kuota, booking
     berhasil + kuota berkurang, duplikat ditolak, hari salah ditolak,
     kuota penuh ditolak, guard dev auth (401/403/nonaktif), dan daftar
     booking hanya milik sendiri.

## Mobile Flutter (`mobile/`)

- Scaffold: `flutter create --org id.ac.del.pam.kelompok6
  --project-name rs_aman_damai --platforms=android` dengan Flutter 3.50.3,
  lalu kode aplikasi ditulis di `lib/` (models, services, data dummy,
  screens). Constraint SDK diturunkan ke `^3.5.0` dan paket `material_ui`
  bawaan scaffold baru diganti `http: ^1.2.2` agar kompatibel dengan
  Flutter 3.47.3/Dart 3.13.3 di laptop obed; import `material.dart` yang di
  Flutter baru berstatus info deprecation diabaikan khusus di
  `analysis_options.yaml` dengan alasan kompatibilitas tersebut.
- Layar: beranda pasien (profil RS dari API, fallback dummy ditandai),
  cari dokter (pencarian nama, fallback dummy ditandai), detail dokter
  (pilih tanggal, jadwal, sisa kuota, tombol booking nonaktif bila penuh),
  form booking (keluhan, ringkasan, pesan error server), hasil booking
  (kode, status menunggu pembayaran, batas bayar), dan login placeholder
  yang menyatakan Firebase belum aktif. Tema hijau RS Aman dan Damai.
  AndroidManifest: izin INTERNET + cleartext untuk backend lokal, label
  "RS Aman dan Damai". Tidak ada google-services.json/API key karangan.
- Alamat API bawaan `http://10.0.2.2:8000/api/v1` (emulator Android),
  dapat diganti `--dart-define=API_BASE_URL=...` untuk HP fisik.
- Hasil uji nyata di mesin popoyo (Flutter 3.50.3):
  - `flutter pub get` sukses
  - `flutter analyze` → **No issues found!**
  - `flutter test` → **All tests passed! (2 tests)**: widget beranda
    menampilkan nama RS + menu cari dokter dengan repository dummy, dan
    model booking membaca respons API.
  - Belum diuji `flutter run` di emulator/HP dari mesin popoyo (tidak ada
    Android SDK/emulator di sini); itu langkah verifikasi obed di laptopnya
    yang sudah punya Android SDK 36 dan 3 connected devices.

## Git lokal

Repo git lokal diinisialisasi di folder proyek (branch `main`) dengan
`.gitignore` yang memblokir `.env`, vendor, build Flutter, dan secret.
Belum ada commit karena identitas git kelompok belum jelas dan repo GitHub
belum dibuat; instruksi commit + push ada di README proyek. Tidak ada repo
GitHub yang dibuat dan tidak ada pihak yang dihubungi dari mesin ini.

## Blocker dan kebutuhan berikutnya dari obed/kelompok

1. Verifikasi PHP 8.4 di laptop obed: output `php -v`,
   `composer --version`, dan cek ekstensi `pdo_pgsql` setelah instalasi
   berdampingan di `C:\php84` (XAMPP 8.2 lama tidak dihapus).
2. Obed menjalankan backend + `flutter analyze/test/run` di laptopnya dan
   melaporkan hasilnya (termasuk IP laptop bila memakai HP fisik).
3. Repo GitHub kelompok untuk push struktur proyek ini.
4. `google-services.json` Firebase untuk F01; Google Maps API key untuk F05.
5. Pembagian tugas anggota untuk laporan PDF.
6. Review Claude atas skema/aturan kuota-antrean-status dan dev auth
   sementara sebelum coding besar berikutnya (sesuai pembagian peran).
