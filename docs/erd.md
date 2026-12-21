# ERD — Rumah Sakit Aman dan Damai

Skema lengkap dan dapat dijalankan ada di `../database/schema.sql`; data dummy
di `../database/seed_dummy.sql`. Dokumen ini menjelaskan rancangannya.

## Diagram (Mermaid)

```mermaid
erDiagram
    roles ||--o{ users : "memiliki"
    users ||--o| doctors : "akun dokter"
    specializations ||--o{ doctors : "bidang"
    doctors ||--o{ doctor_schedules : "jadwal berulang"
    users ||--o{ bookings : "pasien membuat"
    doctors ||--o{ bookings : "dituju"
    doctor_schedules ||--o{ bookings : "sesi dipilih"
    bookings ||--o{ payments : "dibayar"
    users ||--o{ payments : "admin memverifikasi"
    bookings ||--o| medical_records : "hasil pemeriksaan"
    doctors ||--o{ medical_records : "mencatat"
    bookings ||--o| reviews : "diulas"
    users ||--o{ reviews : "pasien menulis"
    doctors ||--o{ reviews : "dinilai"
    bookings ||--o{ bookings : "jadwal ulang dari"
    users ||--o{ fcm_tokens : "perangkat"

    roles {
        bigint id PK
        varchar code UK "admin|dokter|pasien"
        varchar name
    }
    users {
        bigint id PK
        bigint role_id FK
        varchar firebase_uid UK "nullable"
        varchar name
        varchar email UK
        varchar phone
        char nik UK "16 digit, pasien"
        date birth_date
        varchar gender "laki_laki|perempuan"
        varchar blood_type "A|B|AB|O"
        text allergies
        boolean is_active
    }
    hospital_profile {
        smallint id PK "selalu 1"
        varchar name
        text address
        numeric latitude
        numeric longitude
        varchar phone
        varchar email
    }
    specializations {
        bigint id PK
        varchar name UK
        text description
        boolean is_active
    }
    doctors {
        bigint id PK
        bigint user_id FK,UK
        bigint specialization_id FK
        varchar license_number UK
        text bio
        numeric consultation_fee
        boolean is_active
    }
    doctor_schedules {
        bigint id PK
        bigint doctor_id FK
        smallint day_of_week "ISO 1=Senin..7=Minggu"
        time start_time
        time end_time
        int quota
        boolean is_active
    }
    bookings {
        bigint id PK
        varchar booking_code UK
        bigint patient_id FK
        bigint doctor_id FK
        bigint schedule_id FK
        date appointment_date
        text complaint
        varchar status
        int queue_number "nullable"
        timestamptz payment_deadline
        timestamptz confirmed_at
        timestamptz cancelled_at
        text cancellation_reason
        bigint rescheduled_from_id FK "nullable"
    }
    payments {
        bigint id PK
        bigint booking_id FK
        numeric amount
        varchar method "transfer|gateway_sandbox"
        varchar bank_name
        varchar sender_name
        text proof_file_path
        varchar status "menunggu_verifikasi|disetujui|ditolak"
        text rejection_note
        bigint verified_by FK
        timestamptz verified_at
    }
    medical_records {
        bigint id PK
        bigint booking_id FK,UK
        bigint doctor_id FK
        text diagnosis
        text treatment
        text prescription
        text notes
    }
    reviews {
        bigint id PK
        bigint booking_id FK,UK
        bigint patient_id FK
        bigint doctor_id FK
        smallint rating "1..5"
        text comment
    }
    fcm_tokens {
        bigint id PK
        bigint user_id FK
        text token UK
        varchar platform
    }
```

## Penjelasan tabel

| Tabel | Isi | Catatan |
|---|---|---|
| `roles` | admin, dokter, pasien | Kode dibatasi CHECK. |
| `users` | Semua akun; profil pasien (F02) di kolom nik s.d. allergies | `firebase_uid` unik; tidak ada password (Firebase Auth). |
| `hospital_profile` | Satu rumah sakit tetap (F03/F05) | PK `id=1` + CHECK, jadi hanya satu baris; diisi seeder. |
| `specializations` | Poliklinik/spesialisasi (F03) | Nama unik; nonaktifkan lewat `is_active`, bukan hapus. |
| `doctors` | Profil dokter (F04): spesialisasi, biaya, bio | Satu user dokter = satu baris dokter; trigger memastikan role user = dokter. |
| `doctor_schedules` | Jadwal praktik **berulang** per hari + kuota sesi (F04) | `day_of_week` ISO 1–7; `end_time > start_time`; unik per dokter+hari+jam. |
| `bookings` | Janji temu pada **tanggal** tertentu (F07, F09–F14, F16) | Lihat aturan status/kuota/antrean di bawah. |
| `payments` | Bukti transfer & verifikasi (F08–F09) | Riwayat penolakan tersimpan; lihat constraint di bawah. |
| `medical_records` | Diagnosis, tindakan, resep (F13–F14) | Satu per booking; hanya dokter booking itu (trigger). |
| `reviews` | Rating & ulasan (F16) | Satu per booking; hanya booking selesai (trigger). |
| `fcm_tokens` | Token perangkat untuk F15 opsional | Disiapkan sejak awal agar tidak migrasi ulang. |

## Jadwal berulang vs tanggal booking dan sisa kuota

Ini keputusan desain terpenting:

- `doctor_schedules` menyimpan pola mingguan: dokter, hari, jam, kuota.
  Contoh: dr. Andini, Senin 09.00–12.00, kuota 10.
- `bookings.appointment_date` menyimpan tanggal kunjungan nyata, mis.
  Senin 21 Desember 2026. Trigger menolak tanggal yang harinya tidak cocok
  dengan jadwal, dan jadwal yang bukan milik dokter yang dipilih.
- **Sisa kuota** untuk satu tanggal dihitung, bukan disimpan:
  `sisa_kuota(schedule_id, tanggal)` = kuota jadwal − jumlah booking pada
  jadwal+tanggal itu yang berstatus memakai kuota
  (`menunggu_pembayaran`, `menunggu_verifikasi`, `terkonfirmasi`, `diperiksa`,
  `selesai`). Booking `dibatalkan`/`ditolak` tidak memakai kuota, jadi
  pembatalan otomatis membebaskan satu tempat pada tanggal itu saja, tanpa
  memengaruhi tanggal lain dengan jadwal yang sama.
- Perlindungan saat booking bersamaan: API mengunci baris jadwal dalam
  transaksi (`lockForUpdate()`) sebelum menghitung pemakaian kuota dan
  insert, sehingga booking pada jadwal yang sama terserialisasi; trigger
  MySQL `trg_validasi_booking_insert/update` menegakkan batas yang sama.

## Constraint dan perlindungan data

- **Status booking** dibatasi CHECK ke tujuh nilai resmi; booking
  `terkonfirmasi`/`diperiksa`/`selesai` wajib punya `queue_number`; booking
  `dibatalkan` wajib punya `cancelled_at`.
- **Nomor antrean** unik per (dokter, tanggal) lewat generated column
  `queue_unique_key` + unique index (pengganti partial index di MySQL);
  nomor tidak dipakai ulang walau booking batal.
- **Booking aktif ganda** dicegah: satu pasien, satu jadwal, satu tanggal,
  hanya satu booking yang tidak batal/ditolak.
- **Pembayaran**: penolakan wajib `rejection_note`; keputusan verifikasi wajib
  `verified_by` + `verified_at`; satu pembayaran menunggu dan satu pembayaran
  disetujui per booking (generated column `pending_unique_key` /
  `approved_unique_key` + unique index).
- **Profil pasien**: NIK 16 digit unik bila diisi; gender dan golongan darah
  dibatasi nilai sah; tanggal lahir tidak boleh di masa depan.
- **Ulasan**: rating 1–5; trigger memastikan booking `selesai` dan
  pasien/dokter sesuai booking; satu ulasan per booking.
- **Rekam medis**: trigger memastikan dokter pencatat adalah dokter booking.
- **Index** untuk pencarian dokter per spesialisasi, jadwal per dokter+hari,
  booking per pasien/tanggal dan dokter/tanggal/status, pembayaran per
  booking, dan ulasan per dokter.
- **View** `v_booking_detail` menggabungkan booking, pasien, dokter,
  spesialisasi, dan jadwal untuk tiket, riwayat, dan daftar pasien dokter.

Aturan yang sengaja ditegakkan di **API**, bukan database: batas waktu bayar,
batas batal/jadwal ulang H-1, transisi status yang sah, dan otorisasi role
per endpoint (lihat `kontrak-api.md`).
