# Bukti Uji Konversi MySQL — 19 Desember 2026

Keputusan terbaru obed: database proyek diganti dari PostgreSQL menjadi
**MySQL**. Bukti uji PostgreSQL di `bukti-uji-fondasi.md` dan
`bukti-uji-scaffold.md` adalah **historis/superseded**, bukan bukti aktif.

## Lingkungan uji

- Server: **MySQL 8.0.46-0ubuntu0.24.04.6** (paket resmi Ubuntu 24.04,
  diunduh `apt-get download` dan diekstrak user-space di
  `~/workspace/tools/mysql8/`; cluster sementara di `/tmp`, port 3307).
- PHP uji: 8.3.6 portable dengan `pdo_mysql` (paket `php8.3-mysql` resmi).
- MariaDB XAMPP di laptop obed **belum** diuji langsung; fitur yang dipakai
  (InnoDB, utf8mb4, CHECK, generated column, trigger, fungsi) kompatibel
  MariaDB, tetapi klaim teruji hanya untuk MySQL 8.0.46 di atas.

## Desain pengganti partial unique index

MySQL tidak punya partial unique index, jadi jaminan unik bersyarat memakai
generated column `STORED` yang bernilai NULL bila syarat tidak berlaku,
ditambah unique index (NULL tidak dianggap sama):

| Jaminan | Generated column |
|---|---|
| Satu booking aktif per pasien+jadwal+tanggal | `bookings.active_unique_key` |
| Nomor antrean unik per dokter+tanggal | `bookings.queue_unique_key` |
| Satu pembayaran menunggu verifikasi per booking | `payments.pending_unique_key` |
| Satu pembayaran disetujui per booking | `payments.approved_unique_key` |

Karena generated column payments bergantung pada `booking_id`, FK payments ke
bookings tidak memakai `ON DELETE CASCADE`.

Keamanan kuota: `BookingService` menjalankan validasi + insert dalam satu
transaksi dan mengunci baris jadwal (`lockForUpdate()`); trigger MySQL
`trg_validasi_booking_insert/update` menegakkan role pasien, kepemilikan
jadwal, kecocokan hari, dan batas kuota di level database. Trigger lain:
validasi user dokter, rekam medis, ulasan, dan tanggal lahir. Fungsi
`sisa_kuota(schedule_id, tanggal)` dan view `v_booking_detail` tersedia.

## Hasil uji

1. `database/schema.sql` + `database/seed_dummy.sql` dari database kosong:
   **OK**; roles 3, users 8, specializations 6, doctors 4, schedules 8;
   `sisa_kuota` Senin berikutnya = 10; view `v_booking_detail` ada.
2. `php artisan migrate:fresh --seed` di MySQL: **OK**; seed dijalankan ulang
   (`db:seed`) juga OK (idempoten, id dummy stabil).
3. Test otomatis penuh di MySQL: **OK (10 tests, 42 assertions)**, dijalankan
   dua kali berturut-turut (memastikan `migrate:fresh` berulang tidak gagal
   karena stored function lama). Termasuk test khusus MySQL: generated
   unique key pembayaran pending, CHECK penolakan tanpa catatan, antrean
   dobel ditolak, ulasan sebelum selesai ditolak trigger, rekam medis dokter
   lain ditolak trigger, rekam medis + ulasan sah setelah selesai, dan
   `sisa_kuota()` = 9 setelah satu booking.
4. Test otomatis SQLite (cepat, bukan database utama): **OK (10 tests,
   35 assertions, 1 skipped** khusus MySQL).
5. Endpoint HTTP nyata (dev auth sementara, Senin 21 Desember 2026):
   health `database: connected`; sisa kuota sebelum booking 10; booking
   pasien dummy **201** `BK-20261221-0001` status `menunggu_pembayaran`;
   duplikat **400**; hari salah **400**; tanpa header **401**; Admin **403**;
   sisa kuota sesudah booking **9**. Kuota penuh dan pembebasan kuota saat
   batal tercakup test otomatis nomor 3.
