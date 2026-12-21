# Checklist Fungsi F01–F16

Pemetaan fungsi modul ke layar, endpoint, dan tabel. Status per 19 Desember
2026 (tahap scaffold + alur vertikal pertama): scaffold Laravel 13 dan
Flutter selesai; F06 dan F07 terimplementasi backend+mobile dan teruji
(booking memakai dev auth sementara, bukan Firebase). F01 masih placeholder
menunggu `google-services.json`. Bukti: `bukti-uji-scaffold.md`.

Status: `dirancang` → `backend` → `mobile` → `teruji`.

| Kode | Fungsi | Role | Layar | Endpoint utama | Tabel | Status |
|---|---|---|---|---|---|---|
| F01 | Registrasi & login Firebase | Semua | Login/Registrasi | `POST /auth/register`, `POST /auth/login`, `GET /auth/me` | users, roles | dirancang (layar placeholder/dev mode; menunggu google-services.json) |
| F02 | Kelola profil pasien | Pasien | Profil pasien | `GET/PUT /profile` | users | dirancang |
| F03 | Kelola poliklinik; profil RS tetap | Admin | Kelola poliklinik | `/admin/specializations`, `GET /hospital` | specializations, hospital_profile | backend sebagian (GET /hospital + GET /specializations teruji; CRUD Admin belum) |
| F04 | Kelola dokter & jadwal praktik | Admin | Kelola dokter, kelola jadwal | `/admin/doctors`, `/admin/doctors/{id}/schedules` | doctors, doctor_schedules, users | dirancang |
| F05 | Lokasi & rute RS (Maps) | Pasien | Lokasi & rute | `GET /hospital` + Google Maps SDK | hospital_profile | dirancang |
| F06 | Cari dokter, jadwal, sisa kuota, rating | Pasien | Cari dokter, detail dokter | `GET /doctors`, `GET /doctors/{id}/schedules?date=` | doctors, doctor_schedules, bookings, reviews | teruji (backend + mobile, fallback dummy ditandai) |
| F07 | Booking janji temu | Pasien | Booking | `POST /bookings` | bookings | teruji (backend + mobile, dev auth sementara bukan Firebase) |
| F08 | Pembayaran upload bukti | Pasien | Pembayaran | `POST /bookings/{id}/payments` | payments, bookings | dirancang |
| F09 | Verifikasi & konfirmasi + antrean + QR | Admin | Verifikasi pembayaran | `POST /admin/payments/{id}/approve|reject` | payments, bookings | dirancang |
| F10 | Tiket offline SQLite | Pasien | Detail booking/tiket | `GET /bookings/{id}` → SQLite lokal | bookings (server), SQLite (lokal) | dirancang |
| F11 | Batal & jadwal ulang | Pasien, Admin | Batal/jadwal ulang, booking saya | `POST /bookings/{id}/cancel|reschedule` | bookings | dirancang |
| F12 | Daftar pasien dokter | Dokter | Daftar pasien per tanggal | `GET /doctor/bookings?date=` | bookings, users | dirancang |
| F13 | Hasil pemeriksaan | Dokter | Input hasil pemeriksaan | `PATCH /doctor/bookings/{id}/status`, `PUT .../medical-record` | medical_records, bookings | dirancang |
| F14 | Riwayat + PDF ringkasan | Pasien | Riwayat kunjungan | `GET /history`, `GET /history/{id}` → PDF lokal | bookings, medical_records | dirancang |
| F15 | Notifikasi FCM (opsional) | Semua | — (notifikasi sistem) | `POST/DELETE /fcm-tokens` | fcm_tokens | dirancang (opsional) |
| F16 | Rating & ulasan dokter | Pasien | Beri ulasan | `POST /bookings/{id}/review`, `GET /doctors/{id}/reviews` | reviews, bookings | dirancang |

## Fondasi yang sudah teruji

- Skema MySQL + seed dummy berjalan dari database kosong.
- Sisa kuota per tanggal, penolakan kuota penuh, pembebasan kuota saat batal,
  keunikan nomor antrean, kecocokan hari jadwal, penolakan pembayaran tanpa
  catatan, dan ulasan hanya setelah selesai — teruji di MySQL 8.0.46
  (lihat `bukti-uji-mysql.md`; bukti PostgreSQL lama historis/superseded).

## Urutan implementasi

Mengikuti milestone di `rencana-proyek.md`: F01–F02 → F03–F06 → F07–F09 →
F10–F11 → F12–F14 + F16 → F15 (opsional) → laporan & ZIP sebelum
9 Januari 2027.
