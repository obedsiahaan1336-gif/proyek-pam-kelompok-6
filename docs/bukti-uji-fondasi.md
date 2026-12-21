# Bukti Uji Fondasi — Skema & Seed PostgreSQL

> **HISTORIS / SUPERSEDED:** bukti PostgreSQL lama. Database aktif proyek
> sekarang MySQL; bukti aktif ada di `bukti-uji-mysql.md`.

Tanggal uji: 19 Desember 2026. Mesin: PostgreSQL 16 sementara
(`initdb` di `/usr/lib/postgresql/16/bin`, cluster sekali pakai di `/tmp`,
dihapus setelah uji). Database uji dibuat kosong, lalu:

```bash
psql -d pam_kelompok6_test -v ON_ERROR_STOP=1 -f database/schema.sql    # exit 0
psql -d pam_kelompok6_test -v ON_ERROR_STOP=1 -f database/seed_dummy.sql # exit 0
```

## Hasil uji

| # | Skenario | Hasil |
|---|---|---|
| 1 | Jumlah data seed | roles 3, users 8, doctors 4, schedules 8, rumah sakit "Rumah Sakit Aman dan Damai" |
| 2 | Sisa kuota awal jadwal 1 (Senin, kuota 10) pada 2026-12-21 | 10 |
| 3 | Booking pasien dummy pada jadwal 1 tanggal 2026-12-21 | Berhasil, status `menunggu_pembayaran`; sisa kuota menjadi 9 |
| 4 | Upload pembayaran → Admin setujui → booking dikonfirmasi | Pembayaran `menunggu_verifikasi` → `disetujui`; booking `terkonfirmasi`, `queue_number` 1 |
| 5 | Nomor antrean dobel (dokter+tanggal+nomor sama) | **Ditolak** database: unique `uq_antrean_dokter_tanggal` |
| 6 | Tanggal tidak cocok hari jadwal (jadwal Senin, tanggal Selasa 2026-12-22) | **Ditolak** trigger: "tanggal 2026-12-22 tidak cocok dengan hari jadwal 1" |
| 7 | Jadwal khusus kuota 1 diisi satu booking | Berhasil; sisa kuota 0 |
| 8 | Booking kedua pada jadwal kuota 1 yang penuh | **Ditolak** trigger: "kuota jadwal 9 pada 2026-12-21 sudah penuh (1/1)" |
| 9 | Booking kuota-1 dibatalkan, lalu pasien lain booking | Sisa kuota kembali 1 setelah batal; booking baru berhasil |
| 10 | Pembayaran ditolak tanpa catatan alasan | **Ditolak** CHECK constraint `payments` |
| 11 | Ulasan sebelum pemeriksaan selesai | **Ditolak** trigger: "ulasan hanya boleh untuk booking selesai..." |
| 12 | Pemeriksaan: `diperiksa` → rekam medis → `selesai` → ulasan rating 5 | Semua berhasil; rating rata-rata dokter 1 = 5.00 dari 1 ulasan |
| 13 | View `v_booking_detail` | 3 booking tampil lengkap (pasien, dokter, spesialisasi, tanggal, jam, status, antrean) |

Semua skenario yang seharusnya berhasil, berhasil; semua skenario yang
seharusnya ditolak, ditolak oleh constraint/trigger database. Tidak ada
perbaikan skema yang diperlukan setelah uji pertama.

## Yang belum diuji pada tahap ini

- Scaffold dan kode Laravel/Flutter (tool php/composer/flutter/dart belum
  tersedia di mesin kerja) — belum dibuat, tidak diklaim selesai.
- Verifikasi Firebase ID Token, Google Maps, SQLite offline, QR, dan PDF —
  menyusul pada milestone implementasi setelah kredensial kelompok tersedia.
- Beban bersamaan (concurrency) diuji sebatas desain kunci baris jadwal pada
  trigger; uji beban nyata dilakukan saat API sudah berjalan.
