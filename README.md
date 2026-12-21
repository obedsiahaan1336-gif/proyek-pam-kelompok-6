# Aplikasi Kesehatan — Rumah Sakit Aman dan Damai

Tugas Besar **4232103 Pengembangan Aplikasi Mobile (PAM)**, **Kelompok 6**,
**Studi Kasus III – Aplikasi Kesehatan** untuk satu rumah sakit fiktif bernama
**Rumah Sakit Aman dan Damai**.

Aplikasi memudahkan pasien mencari dokter, melihat jadwal praktik, melakukan
booking janji temu beserta pembayaran, memperoleh nomor antrean dan tiket,
serta melihat riwayat pemeriksaan. Dokter memantau daftar pasien dan mencatat
hasil pemeriksaan. Admin mengelola poliklinik, dokter, jadwal, dan verifikasi
pembayaran.

> Ini proyek kuliah dengan data dummy. Bukan sistem rumah sakit sungguhan dan
> tidak terhubung ke rumah sakit mana pun.

**Deadline pengumpulan: 9 Januari 2027** (ZIP
`4232103_TugasBesar_PAM_Kelompok6.zip` berisi proyek aplikasi, database, dan
laporan PDF).

## Stack

| Bagian | Teknologi |
|---|---|
| Aplikasi mobile | Flutter (Android) |
| REST API | Laravel 13 |
| Database | MySQL 8 (MariaDB XAMPP kompatibel) |
| Autentikasi | Firebase Authentication (email/password) |
| Penyimpanan lokal | SQLite (tiket booking offline) + read/write file (PDF ringkasan) |
| Google SDK | Google Maps (lokasi & rute rumah sakit) |
| Notifikasi | Firebase Cloud Messaging (F15, opsional) |
| Pembayaran | Upload bukti transfer, diverifikasi Admin |

## Struktur repo

```text
.
├── README.md                  # berkas ini
├── docs/
│   ├── rencana-proyek.md      # asumsi, scope, layar, milestone, aturan bisnis
│   ├── erd.md                 # ERD (Mermaid) + penjelasan tabel/constraint
│   ├── kontrak-api.md         # endpoint REST per fungsi/role
│   ├── checklist-fungsi.md    # pemetaan F01–F16 ke layar/endpoint/tabel
│   ├── bukti-uji-mysql.md     # bukti uji aktif konversi MySQL
│   └── bukti-uji-fondasi.md   # historis (PostgreSQL, superseded)
├── database/
│   ├── schema.sql             # skema MySQL (jalan dari database kosong)
│   └── seed_dummy.sql         # data dummy: role, RS, dokter, jadwal, akun
├── backend/                   # Laravel 13 REST API (lihat backend/README.md)
└── mobile/                    # Flutter Android (lihat mobile/README.md)
```

## Status pengerjaan

Tahap **fondasi + scaffold + alur vertikal pertama selesai dan teruji**
(19 Desember 2026):

- [x] Rencana proyek, asumsi, dan aturan bisnis (`docs/rencana-proyek.md`)
- [x] ERD dan skema MySQL (`docs/erd.md`, `database/schema.sql`)
- [x] Seed data dummy (`database/seed_dummy.sql`)
- [x] Kontrak API (`docs/kontrak-api.md`)
- [x] Konversi database ke MySQL teruji di MySQL 8.0.46: schema+seed dari
      kosong, migration+seed, booking/kuota/antrean/pembayaran/ulasan
      (`docs/bukti-uji-mysql.md`)
- [x] Scaffold Laravel 13 di `backend/` (migration/seeder setara skema,
      endpoint health/hospital/spesialisasi/dokter/jadwal/booking teruji
      di MySQL 8 + test otomatis; lihat `docs/bukti-uji-mysql.md`)
- [x] Scaffold Flutter di `mobile/` (beranda pasien, cari dokter, detail +
      jadwal + sisa kuota, form booking, hasil booking; fallback data dummy
      ditandai jelas; login placeholder/dev mode menunggu Firebase)
- [ ] Implementasi sisa F01–F16 sesuai milestone di `docs/rencana-proyek.md`
      (F06/F07 sudah jalan dengan dev auth sementara; F01 Firebase belum)
- [ ] Laporan PDF dan paket ZIP pengumpulan

## Cara menjalankan

Database MySQL (di laptop obed: nyalakan **MySQL dari XAMPP Control Panel**,
lalu buat database `pam_kelompok6` lewat phpMyAdmin/DBeaver; XAMPP lama tidak
dihapus dan PHP tetap dari `D:\php84`):

```sql
CREATE DATABASE pam_kelompok6 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

Skema+seed SQL mandiri (untuk pengumpulan database) bila diperlukan:

```bat
mysql -u root -p pam_kelompok6 < database\schema.sql
mysql -u root -p pam_kelompok6 < database\seed_dummy.sql
```

Backend dan mobile (detail + syarat PHP >= 8.3 untuk Laravel 13 ada di
`backend/README.md` dan `mobile/README.md`):

```bash
# backend (Laravel)
cd backend && composer install && cp .env.example .env
php artisan key:generate && php artisan migrate --seed
php artisan serve

# mobile (Flutter)
cd mobile && flutter pub get && flutter run
```

## Yang masih menunggu obed/kelompok

1. **Repo GitHub** — belum dibuat. Git lokal sudah diinisialisasi di folder
   ini (belum ada commit; identitas git kelompok belum jelas). Buat repo
   kosong di GitHub lalu push isi folder ini; instruksinya di bawah.
2. **Firebase** — `google-services.json` dari Firebase Console kelompok
   (untuk F01). Jangan kirim password akun; cukup berkas konfigurasinya.
3. **Google Maps API key** — dari Google Cloud kelompok (untuk F05), dibatasi
   untuk aplikasi Android kelompok.
4. **Pembagian tugas anggota** — ditunda; dibutuhkan untuk laporan PDF.
5. **Perangkat demo** — HP Android atau emulator untuk pengujian akhir.

Secret (`.env`, API key, kredensial Firebase Admin) tidak boleh masuk repo;
sudah diblokir lewat `.gitignore`.

5. **PHP di laptop obed sudah terverifikasi** — PHP 8.6.1 berdampingan di
   `D:\php84` (nama folder lama; XAMPP/PHP 8.2 tidak dihapus), Composer
   2.9.1 memakainya. Untuk MySQL, pastikan ekstensi `pdo_mysql` aktif di
   `D:\php84\php.ini` (cek `php -m | findstr mysql`).
   Laptop obed: Windows, Flutter 3.47.3/Dart 3.13.3, Android SDK 36.

## Push ke GitHub (setelah repo kosong dibuat kelompok)

```bash
git add .
git commit -m "Fondasi + scaffold Laravel/Flutter + alur booking pertama"
git branch -M main
git remote add origin https://github.com/<akun-atau-organisasi>/<repo>.git
git push -u origin main
```

Jangan commit `backend/.env`, `google-services.json`, atau API key;
semuanya sudah diblokir `.gitignore`.

## Dokumen terkait

- Modul tugas: `4232103_Tugas_Besar_PAM_2627.pdf` (Studi Kasus III, F01–F16;
  F15 opsional, sisanya wajib).
- Aturan status booking, kuota, antrean, pembayaran, pembatalan/jadwal ulang,
  dan ulasan: `docs/rencana-proyek.md`.
