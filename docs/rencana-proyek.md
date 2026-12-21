# Rencana Proyek — Tugas Besar PAM Kelompok 6

Studi Kasus III: Aplikasi Kesehatan untuk satu rumah sakit fiktif,
**Rumah Sakit Aman dan Damai**. Deadline pengumpulan **9 Januari 2027**.

Ini proyek kuliah kecil. Requirement diambil dari modul
`4232103_Tugas_Besar_PAM_2627.pdf`; alur dan tampilan mengacu pola umum
aplikasi rumah sakit. Tidak ada riset requirement ke stakeholder dan tidak ada
data rumah sakit sungguhan — semua data dummy.

## Stack yang diputuskan

- **Mobile:** Flutter (Android)
- **REST API:** Laravel 13
- **Database:** MySQL 8 (keputusan terbaru obed menggantikan PostgreSQL;
  MariaDB dari XAMPP kompatibel untuk fitur yang dipakai)
- **Autentikasi:** Firebase Authentication email/password (F01). Setelah login,
  Firebase ID Token dikirim ke API, diverifikasi, lalu dipetakan ke user dan
  role di database. Token sesi disimpan lokal di aplikasi.
- **Google SDK:** Google Maps untuk lokasi dan rute rumah sakit (F05).
- **Penyimpanan lokal:** SQLite untuk tiket booking offline (F10) dan
  read/write file untuk PDF ringkasan pemeriksaan (F14).
- **Pembayaran:** upload bukti transfer, diverifikasi Admin (bukan payment
  gateway, supaya sederhana dan tidak tergantung akun sandbox).
- **Notifikasi:** FCM (F15) opsional, dikerjakan terakhir bila waktu cukup.

## Asumsi

1. Aplikasi hanya untuk **satu rumah sakit**; profil rumah sakit (nama, alamat,
   koordinat, kontak) tetap dan disiapkan lewat seeder, tidak dikelola Admin.
2. Tiga role: **Admin**, **Dokter**, **Pasien**. Akun Admin dan Dokter dibuat
   lewat seeder/Admin; pasien mendaftar sendiri lewat aplikasi.
3. Jadwal praktik dokter **berulang per hari dalam seminggu** (mis. Senin
   09.00–12.00, kuota 10). Booking memilih **tanggal** yang harinya cocok
   dengan jadwal.
4. Biaya konsultasi per dokter; jumlah pembayaran sama dengan biaya konsultasi
   saat booking dibuat.
5. Booking yang belum dibayar punya batas waktu bayar (mis. 2 jam atau sebelum
   hari pemeriksaan, mana yang lebih dulu); lewat batas, booking dapat
   dibatalkan Admin/sistem dan kuota kembali.
6. Pembatalan dan jadwal ulang hanya boleh **sebelum hari pemeriksaan**
   (paling lambat H-1 pukul 23.59). Aturan ini ditegakkan di API.
7. Nomor antrean diberikan saat pembayaran disetujui, urut per dokter per
   tanggal, dan tidak dipakai ulang walau booking dibatalkan.
8. Satu booking selesai hanya boleh diulas satu kali oleh pasiennya.
9. Rekam medis bersifat ringkas: diagnosis, tindakan, resep, catatan.
10. Semua nama dokter, pasien, NIK, dan nomor izin pada seed adalah dummy.

## Scope fungsi F01–F16

| Kode | Fungsi | Role | Wajib? |
|---|---|---|---|
| F01 | Registrasi & login Firebase Auth, token diverifikasi API, pemetaan role | Admin, Dokter, Pasien | Wajib |
| F02 | Kelola profil pasien (NIK, tgl lahir, gender, gol. darah, alergi, telepon) | Pasien | Wajib |
| F03 | Kelola poliklinik/spesialisasi; profil RS tetap via seeder | Admin | Wajib |
| F04 | Kelola dokter & jadwal praktik (hari, jam, kuota) | Admin | Wajib |
| F05 | Lokasi & rute rumah sakit (Google Maps), jarak dari pasien | Pasien | Wajib |
| F06 | Cari dokter (nama/spesialisasi/hari), profil, jadwal, sisa kuota, rating | Pasien | Wajib |
| F07 | Booking janji temu + keluhan; status menunggu pembayaran; kuota berkurang | Pasien | Wajib |
| F08 | Pembayaran: upload bukti transfer; status menunggu verifikasi | Pasien | Wajib |
| F09 | Verifikasi pembayaran; disetujui → terkonfirmasi + nomor antrean + QR | Admin | Wajib |
| F10 | Tiket booking offline dari SQLite (antrean, QR, jadwal, lokasi) | Pasien | Wajib |
| F11 | Batal & jadwal ulang booking sebelum batas waktu; kuota dikembalikan | Pasien, Admin | Wajib |
| F12 | Daftar pasien dokter per tanggal (terkonfirmasi, keluhan, data pasien) | Dokter | Wajib |
| F13 | Hasil pemeriksaan: status menunggu/diperiksa/selesai, diagnosis, tindakan, resep | Dokter | Wajib |
| F14 | Riwayat kunjungan + simpan ringkasan pemeriksaan PDF | Pasien | Wajib |
| F15 | Notifikasi & pengingat FCM (verifikasi, konfirmasi/batal, H-1) | Semua | Opsional |
| F16 | Rating & ulasan dokter setelah pemeriksaan selesai | Pasien | Wajib |

## Daftar layar per role

### Pasien
1. Splash & onboarding singkat
2. Login / Registrasi
3. Beranda (profil RS ringkas, menu, booking terdekat)
4. Lokasi & rute rumah sakit (peta)
5. Cari dokter (pencarian + filter spesialisasi/hari)
6. Detail dokter (profil, rating, jadwal, sisa kuota per tanggal)
7. Booking (pilih tanggal/jadwal, isi keluhan, ringkasan biaya)
8. Pembayaran (instruksi transfer, upload bukti)
9. Booking saya (daftar per status)
10. Detail booking / tiket (nomor antrean, QR; tersimpan offline)
11. Batal / jadwal ulang
12. Riwayat kunjungan & detail hasil pemeriksaan (+ unduh PDF)
13. Beri ulasan dokter
14. Profil pasien (lihat & ubah)

### Admin
1. Login
2. Dashboard / rekap booking (per status, hari ini)
3. Kelola poliklinik (daftar, tambah, ubah, nonaktifkan)
4. Kelola dokter (daftar, tambah, ubah, nonaktifkan)
5. Kelola jadwal praktik per dokter (hari, jam, kuota)
6. Verifikasi pembayaran (daftar menunggu, lihat bukti, setujui/tolak + catatan)
7. Daftar booking (filter tanggal/status/dokter, batalkan)

### Dokter
1. Login
2. Jadwal praktik saya
3. Daftar pasien per tanggal (terkonfirmasi, antrean, keluhan)
4. Detail pasien & booking
5. Input hasil pemeriksaan (status, diagnosis, tindakan, resep)
6. Profil dokter (lihat)

## Aturan bisnis

### Status booking

```text
menunggu_pembayaran ──upload bukti──▶ menunggu_verifikasi
        ▲                                   │
        │ pembayaran ditolak                ├─ disetujui ─▶ terkonfirmasi
        └───────────────────────────────────┘                    │
                                                                 ▼
dibatalkan ◀── batal (sebelum H-1) ── (semua status awal)    diperiksa
                                                                 │
                                                                 ▼
                                                               selesai ─▶ boleh diulas (F16)
ditolak: booking ditolak Admin (mis. data tidak valid); kuota bebas.
```

- Transisi status hanya lewat endpoint API yang sah; aplikasi tidak mengubah
  status langsung di database.
- `terkonfirmasi`, `diperiksa`, dan `selesai` wajib punya nomor antrean
  (ditegakkan constraint database).

### Kuota

- Kuota melekat pada **jadwal berulang** (per sesi per hari), tetapi pemakaian
  dihitung per **tanggal**: sisa kuota tanggal tertentu = kuota jadwal −
  booking pada jadwal+tanggal itu yang berstatus memakai kuota
  (`menunggu_pembayaran`, `menunggu_verifikasi`, `terkonfirmasi`,
  `diperiksa`, `selesai`).
- Booking `dibatalkan`/`ditolak` tidak memakai kuota.
- Pembayaran ditolak → booking kembali `menunggu_pembayaran` (unggah ulang),
  kuota tetap terpakai selama belum dibatalkan/lewat batas bayar.
- Perlindungan: API mengunci baris jadwal dalam transaksi
  (`lockForUpdate()`) sebelum memeriksa kuota dan insert; trigger MySQL
  menegakkan batas kuota yang sama di database.
- Satu pasien tidak boleh punya dua booking aktif pada jadwal+tanggal sama
  (generated column `active_unique_key` + unique index; MySQL tidak punya
  partial unique index).

### Antrean

- Nomor antrean dibuat **saat pembayaran disetujui** (F09), urutan berikutnya
  untuk dokter+tanggal tersebut, di dalam transaksi API.
- Unik per (dokter, tanggal, nomor) di database; nomor booking yang batal
  tidak dipakai ulang pada hari yang sama.
- QR tiket berisi kode booking (bukan data medis), cukup untuk ditunjukkan
  saat datang.

### Pembayaran

- Pasien mengunggah bukti transfer (kamera/galeri) + nama bank + nama pengirim;
  status pembayaran `menunggu_verifikasi`, booking ikut
  `menunggu_verifikasi`.
- Admin menyetujui → pembayaran `disetujui`, booking `terkonfirmasi`, nomor
  antrean + QR terbit.
- Admin menolak wajib mengisi catatan alasan → pembayaran `ditolak`, booking
  kembali `menunggu_pembayaran`, pasien dapat mengunggah ulang.
- Satu booking hanya boleh punya satu pembayaran menunggu verifikasi dan satu
  pembayaran disetujui (generated column + unique index); riwayat penolakan
  tetap tersimpan.

### Pembatalan & jadwal ulang (F11)

- Hanya sebelum hari pemeriksaan (paling lambat H-1 23.59 waktu setempat);
  ditegakkan API. Admin juga dapat membatalkan dengan alasan.
- Pembatalan membebaskan kuota (status `dibatalkan` tidak memakai kuota).
- Jadwal ulang = booking lama dibatalkan + booking baru dibuat pada jadwal/
  tanggal baru, dengan `rescheduled_from_id` menunjuk booking asal. Jika
  pembayaran lama sudah disetujui, status pembayaran dibawa sesuai kebijakan
  API (booking baru langsung `terkonfirmasi` dengan antrean baru) — keputusan
  final dicatat saat implementasi milestone 4 dan direview Claude.
- Booking `diperiksa`/`selesai` tidak dapat dibatalkan/diubah jadwalnya.

### Pemeriksaan & ulasan

- Dokter hanya melihat pasien terkonfirmasi pada jadwalnya sendiri.
- Status pemeriksaan mengikuti status booking: `terkonfirmasi` (menunggu) →
  `diperiksa` → `selesai`. Hasil pemeriksaan (diagnosis, tindakan, resep)
  disimpan di `medical_records`, satu per booking, hanya oleh dokter booking
  tersebut (trigger database).
- Ulasan (F16) hanya untuk booking `selesai`, oleh pasiennya, untuk dokternya,
  rating 1–5, satu ulasan per booking (trigger + unique). Rating dokter =
  rata-rata ulasan.

### Otorisasi

- Setiap endpoint memeriksa role dari token yang terverifikasi; pasien hanya
  mengakses datanya sendiri, dokter hanya pasien/jadwalnya, Admin mengelola
  data master dan verifikasi. Mengganti ID pada URL tidak boleh membuka data
  orang lain (diuji pada milestone pengujian).

## Milestone sampai pengumpulan (9 Januari 2027)

Tanggal adalah target internal kelompok, disisakan buffer sebelum deadline.

| Milestone | Isi | Target |
|---|---|---|
| 0. Fondasi | Rencana, ERD, skema+seed teruji, kontrak API, checklist | 19 Des 2026 ✅ |
| 1. Scaffold & akun | Repo GitHub; scaffold Laravel+Flutter; Firebase Auth (F01); profil pasien (F02); seeder admin/dokter | 23 Des 2026 |
| 2. Data master & pencarian | CRUD poliklinik/dokter/jadwal (F03–F04); lokasi RS (F05); cari dokter + sisa kuota (F06) | 27 Des 2026 |
| 3. Booking & pembayaran | Booking (F07); upload bukti (F08); verifikasi + antrean + QR (F09) | 30 Des 2026 |
| 4. Tiket & perubahan | Tiket SQLite offline (F10); batal/jadwal ulang (F11) | 2 Jan 2027 |
| 5. Dokter & riwayat | Daftar pasien (F12); hasil pemeriksaan (F13); riwayat + PDF (F14); ulasan (F16) | 5 Jan 2027 |
| 6. Opsional & poles | FCM (F15) bila waktu cukup; perbaikan UI/error; uji semua fungsi per role | 7 Jan 2027 |
| 7. Pengumpulan | Laporan PDF (deskripsi, asumsi, pembagian tugas), dump database, ZIP `4232103_TugasBesar_PAM_Kelompok6.zip` | 8 Jan 2027 |

Alur vertikal pertama yang harus hidup di milestone 1–3:
**login pasien → daftar dokter → pilih jadwal → booking → bayar → Admin
verifikasi → tiket antrean**. Fitur lain menyusul di atas fondasi itu.

## Pembagian kerja popoyo vs Claude

- **Popoyo: pelaksana utama & integrator.** Struktur repo, skema database,
  API Laravel, UI Flutter, integrasi Firebase/Maps/SQLite/QR/PDF, menjalankan
  dan mengetes, memperbaiki error, dokumentasi, laporan, paket ZIP, dan
  mengingat keputusan proyek.
- **Claude: konsultan & reviewer.** Review arsitektur dan skema sebelum coding
  besar; review logika kuota, antrean, status booking, pembayaran,
  pembatalan/jadwal ulang; review keamanan token dan otorisasi role; pendapat
  kedua untuk bug sulit; review akhir sebelum pengumpulan.
- **Obed & kelompok: pemilik keputusan.** Menyetujui asumsi dan tampilan,
  menyiapkan repo GitHub, Firebase, dan Maps API key, menguji di HP/emulator,
  membagi presentasi, dan mengunggah ZIP ke e-course.

Aturan main: satu repo GitHub sebagai sumber kebenaran; popoyo pemilik
integrasi kode utama; Claude menerima pertanyaan review yang spesifik dan
tidak mengedit file yang sama bersamaan; kode dari Claude masuk lewat branch
terpisah atau dikirim ke popoyo untuk diperiksa dan digabungkan; setiap
milestone harus bisa didemokan dan dites.

## Kebutuhan yang masih menunggu kelompok

1. Repo GitHub (belum ada) — struktur folder proyek siap dimasukkan.
2. `google-services.json` Firebase (F01) dan Google Maps API key (F05).
3. Pembagian tugas anggota untuk laporan (ditunda).
4. HP Android/emulator untuk demo dan pengujian akhir.
