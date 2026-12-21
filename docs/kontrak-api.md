# Kontrak API — Rumah Sakit Aman dan Damai

REST API Laravel 13 untuk aplikasi Flutter. Dokumen ini adalah kontrak tahap
fondasi; implementasi mengikuti dokumen ini, dan perubahan kontrak dicatat di
sini lebih dulu.

## Ketentuan umum

- Base URL pengembangan: `http://localhost:8000/api/v1`
  (di HP fisik diganti IP komputer pengembang; produksi menyusul bila ada).
- Format: JSON, kecuali upload bukti pembayaran (`multipart/form-data`).
- Autentikasi: header `Authorization: Bearer <firebase-id-token>`.
  API memverifikasi token ke Firebase, memetakan `firebase_uid` ke `users`,
  dan mengambil role dari database — role tidak pernah dipercaya dari klien.
- Tidak ada kredensial di dokumen ini; contoh token dan data bersifat dummy.

### Bentuk respons

Sukses:

```json
{
  "success": true,
  "message": "OK",
  "data": { }
}
```

Gagal:

```json
{
  "success": false,
  "message": "Kuota jadwal pada tanggal tersebut sudah penuh.",
  "errors": { "schedule_id": ["Kuota penuh"] }
}
```

### Status code

| Code | Arti |
|---|---|
| 200 | Berhasil (GET/PUT/PATCH/aksi) |
| 201 | Berhasil membuat data (POST) |
| 400 | Permintaan tidak sah secara bisnis (mis. kuota penuh, lewat batas batal) |
| 401 | Token tidak ada/tidak valid/kedaluwarsa |
| 403 | Role tidak berhak, atau data bukan milik pengguna |
| 404 | Data tidak ditemukan |
| 409 | Konflik status (mis. booking sudah dibatalkan, pembayaran sudah diverifikasi) |
| 422 | Validasi field gagal |
| 500 | Kesalahan server |

### Otorisasi

- **Publik:** profil rumah sakit, daftar spesialisasi, daftar/detail dokter
  (untuk layar awal sebelum login; boleh juga mewajibkan login — keputusan
  implementasi dicatat di sini bila berubah).
- **Pasien:** hanya data miliknya (profil, booking, pembayaran, riwayat,
  ulasan). ID milik pasien lain menghasilkan 403/404.
- **Dokter:** jadwalnya, daftar pasien terkonfirmasi pada jadwalnya, hasil
  pemeriksaan booking dokternya.
- **Admin:** data master, verifikasi pembayaran, semua booking.
- Pengguna nonaktif (`is_active = false`) ditolak 403.

## Endpoint per fungsi

### F01 — Registrasi & login

Firebase menangani email/password di aplikasi; API menerima tokennya.

| Method | Endpoint | Role | Keterangan |
|---|---|---|---|
| POST | `/auth/register` | Publik (token Firebase baru) | Buat baris user pasien dari token + nama/telepon |
| POST | `/auth/login` | Semua | Verifikasi token, kembalikan profil + role |
| GET | `/auth/me` | Semua | Profil pengguna dari token |
| POST | `/auth/logout` | Semua | Hapus token FCM perangkat ini (sesi Firebase diakhiri di aplikasi) |

Contoh `POST /auth/login`:

```json
// request: tanpa body, header Authorization: Bearer <firebase-id-token>
// response 200
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "id": 6,
    "name": "Pasien Dummy Satu",
    "email": "pasien1@dummy.example.com",
    "role": "pasien"
  }
}
```

Akun Admin dan Dokter dibuat lewat seeder/Admin; registrasi publik selalu
berrole pasien.

### F02 — Profil pasien

| Method | Endpoint | Role |
|---|---|---|
| GET | `/profile` | Pasien |
| PUT | `/profile` | Pasien |

Body PUT (semua opsional kecuali yang divalidasi formatnya): `name`, `phone`,
`nik` (16 digit), `birth_date`, `gender` (`laki_laki`/`perempuan`),
`blood_type` (`A`/`B`/`AB`/`O`), `allergies`, `photo_url`.

### F03 — Poliklinik/spesialisasi & profil rumah sakit

| Method | Endpoint | Role |
|---|---|---|
| GET | `/hospital` | Publik |
| GET | `/specializations` | Publik |
| POST | `/admin/specializations` | Admin |
| PUT | `/admin/specializations/{id}` | Admin |
| DELETE | `/admin/specializations/{id}` | Admin (menonaktifkan) |

`GET /hospital` mengembalikan nama, alamat, `latitude`, `longitude`, telepon,
dan email dari `hospital_profile` (tetap, dari seeder).

### F04 — Dokter & jadwal praktik

| Method | Endpoint | Role |
|---|---|---|
| GET | `/doctors` | Publik |
| GET | `/doctors/{id}` | Publik |
| POST | `/admin/doctors` | Admin |
| PUT | `/admin/doctors/{id}` | Admin |
| DELETE | `/admin/doctors/{id}` | Admin (menonaktifkan) |
| GET | `/doctors/{id}/schedules?date=2026-12-21` | Publik |
| POST | `/admin/doctors/{id}/schedules` | Admin |
| PUT | `/admin/schedules/{id}` | Admin |
| DELETE | `/admin/schedules/{id}` | Admin (menonaktifkan) |

Membuat dokter sekaligus membuat/menautkan user berrole dokter
(`name`, `email`, `specialization_id`, `consultation_fee`, `bio`,
`license_number`). Jadwal: `day_of_week` (1=Senin..7=Minggu), `start_time`,
`end_time`, `quota`.

### F05 — Lokasi & rute rumah sakit

Tidak ada endpoint khusus selain `GET /hospital`. Aplikasi Flutter menampilkan
peta Google Maps pada koordinat rumah sakit, menghitung jarak dari lokasi
pasien, dan membuka rute. API key Maps milik kelompok, tidak disimpan di repo.

### F06 — Cari dokter & lihat jadwal

`GET /doctors?search=andini&specialization_id=1&day_of_week=1`

Respons tiap dokter: `id`, `name`, `specialization`, `consultation_fee`,
`rating` (rata-rata ulasan), `review_count`, `photo_url`, `is_active`.

`GET /doctors/{id}/schedules?date=2026-12-21` mengembalikan jadwal pada hari
tanggal tersebut beserta `quota` dan `remaining_quota` (sisa kuota tanggal
itu, dari fungsi `sisa_kuota`):

```json
{
  "success": true,
  "message": "OK",
  "data": [
    {
      "id": 1,
      "day_of_week": 1,
      "start_time": "09:00",
      "end_time": "12:00",
      "quota": 10,
      "remaining_quota": 9
    }
  ]
}
```

### F07 — Booking janji temu

| Method | Endpoint | Role |
|---|---|---|
| POST | `/bookings` | Pasien |
| GET | `/bookings?status=terkonfirmasi` | Pasien (miliknya) |
| GET | `/bookings/{id}` | Pasien pemilik / Dokter terkait / Admin |

```json
// POST /bookings
{
  "doctor_id": 1,
  "schedule_id": 1,
  "appointment_date": "2026-12-21",
  "complaint": "Demam sejak kemarin"
}

// response 201
{
  "success": true,
  "message": "Booking dibuat, silakan lakukan pembayaran",
  "data": {
    "id": 1,
    "booking_code": "BK-20261221-0001",
    "status": "menunggu_pembayaran",
    "appointment_date": "2026-12-21",
    "doctor_name": "dr. Andini Dummy",
    "consultation_fee": 75000,
    "payment_deadline": "2026-12-19T12:00:00+07:00"
  }
}
```

Gagal 400 bila tanggal lampau, hari tidak cocok, kuota penuh, atau pasien sudah
punya booking aktif pada jadwal+tanggal yang sama.

### F08 — Pembayaran booking

| Method | Endpoint | Role |
|---|---|---|
| POST | `/bookings/{id}/payments` | Pasien pemilik |
| GET | `/bookings/{id}/payments` | Pasien pemilik / Admin |

`multipart/form-data`: `proof` (gambar, maks. 2 MB), `bank_name`,
`sender_name`. Jumlah pembayaran diambil API dari biaya konsultasi booking.
Sukses 201: pembayaran `menunggu_verifikasi`, booking menjadi
`menunggu_verifikasi`. Hanya untuk booking `menunggu_pembayaran` (selain itu
409).

### F09 — Verifikasi pembayaran & konfirmasi

| Method | Endpoint | Role |
|---|---|---|
| GET | `/admin/payments?status=menunggu_verifikasi` | Admin |
| POST | `/admin/payments/{id}/approve` | Admin |
| POST | `/admin/payments/{id}/reject` | Admin |

`reject` wajib body `{ "rejection_note": "Bukti tidak terbaca" }` (422 bila
kosong). `approve` dalam satu transaksi: pembayaran `disetujui`, booking
`terkonfirmasi`, `queue_number` berikutnya untuk dokter+tanggal,
`confirmed_at` terisi. Respons menyertakan nomor antrean dan `booking_code`
untuk QR tiket. Memverifikasi pembayaran yang sudah diputuskan → 409.

### F10 — Tiket booking offline

`GET /bookings/{id}` (F07) mengembalikan data tiket lengkap: `booking_code`,
`queue_number`, dokter, spesialisasi, tanggal, jam, status, dan profil rumah
sakit. Aplikasi menyimpannya ke SQLite setiap kali data berubah, sehingga
tiket tetap terbuka tanpa internet. QR berisi `booking_code`.

### F11 — Batal & jadwal ulang

| Method | Endpoint | Role |
|---|---|---|
| POST | `/bookings/{id}/cancel` | Pasien pemilik / Admin |
| POST | `/bookings/{id}/reschedule` | Pasien pemilik / Admin |

`cancel` body opsional `{ "reason": "Berhalangan" }`; hanya sebelum hari
pemeriksaan (paling lambat H-1 23.59) dan status belum
`diperiksa`/`selesai`/`dibatalkan` (selain itu 400/409). Kuota tanggal itu
bebas kembali.

`reschedule` body `{ "schedule_id": 2, "appointment_date": "2026-12-23" }`:
booking lama dibatalkan, booking baru dibuat dengan `rescheduled_from_id`,
kuota tujuan diperiksa seperti booking baru. Kebijakan pembayaran yang sudah
disetujui diputuskan pada milestone 4 dan dicatat di dokumen ini.

### F12 — Daftar pasien dokter

| Method | Endpoint | Role |
|---|---|---|
| GET | `/doctor/schedules` | Dokter |
| GET | `/doctor/bookings?date=2026-12-21` | Dokter |

Mengembalikan booking terkonfirmasi/di atasnya pada jadwal dokter tersebut,
urut nomor antrean, beserta nama pasien, keluhan, dan data pasien yang relevan.

### F13 — Hasil pemeriksaan

| Method | Endpoint | Role |
|---|---|---|
| PATCH | `/doctor/bookings/{id}/status` | Dokter terkait |
| PUT | `/doctor/bookings/{id}/medical-record` | Dokter terkait |

`PATCH status` body `{ "status": "diperiksa" }` atau `{ "status": "selesai" }`,
hanya transisi maju dari `terkonfirmasi`. `PUT medical-record` body:
`diagnosis`, `treatment`, `prescription`, `notes`.

### F14 — Riwayat kunjungan & PDF

| Method | Endpoint | Role |
|---|---|---|
| GET | `/history` | Pasien |
| GET | `/history/{booking_id}` | Pasien pemilik |

Mengembalikan booking selesai beserta hasil pemeriksaan. Aplikasi Flutter
membuat PDF ringkasan dari data ini dan menyimpannya ke penyimpanan perangkat
(read/write file), lalu dapat dibuka/dibagikan.

### F15 — Notifikasi & pengingat (opsional)

| Method | Endpoint | Role |
|---|---|---|
| POST | `/fcm-tokens` | Semua |
| DELETE | `/fcm-tokens` | Semua |

Body `{ "token": "<fcm-token>", "platform": "android" }`. Server mengirim FCM
saat pembayaran diverifikasi, booking dikonfirmasi/dibatalkan, dan pengingat
H-1. Dikerjakan terakhir bila waktu cukup.

### F16 — Ulasan dokter

| Method | Endpoint | Role |
|---|---|---|
| POST | `/bookings/{id}/review` | Pasien pemilik |
| GET | `/doctors/{id}/reviews` | Publik |

Body `{ "rating": 5, "comment": "Pelayanan ramah" }`. Hanya booking `selesai`
dan belum pernah diulas (selain itu 400/409). Rating dokter pada F06 adalah
rata-rata ulasan ini.

### Rekap Admin (pendukung dashboard)

| Method | Endpoint | Role |
|---|---|---|
| GET | `/admin/bookings?date=&status=&doctor_id=` | Admin |
| GET | `/admin/summary` | Admin |

`summary`: jumlah booking per status, booking hari ini, pembayaran menunggu
verifikasi.
