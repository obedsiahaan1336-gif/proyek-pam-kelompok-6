# Mobile — Aplikasi Flutter

Aplikasi Flutter (Android) Rumah Sakit Aman dan Damai untuk Pasien (Admin
dan Dokter menyusul), terhubung ke REST API Laravel sesuai
`../docs/kontrak-api.md`.

**Status (19 Desember 2026): scaffold + alur pertama pasien.**
Beranda pasien, daftar/cari dokter dari API dengan fallback data dummy yang
ditandai jelas, detail dokter + pilihan tanggal + jadwal + sisa kuota, form
booking, dan layar hasil booking. Login masih placeholder/dev mode yang
jujur: Firebase Authentication belum terpasang karena `google-services.json`
kelompok belum ada, jadi aplikasi memakai Pasien Dummy Satu lewat dev auth
backend. Tidak ada `google-services.json` atau API key karangan di repo.
Hasil analyze/test: lihat `../docs/bukti-uji-scaffold.md`.

Versi tool: scaffold dibuat dengan Flutter 3.50.3/Dart 3.14.3 di mesin
popoyo; laptop obed memakai Flutter 3.47.3/Dart 3.13.3, Android SDK 36.
Constraint SDK di `pubspec.yaml` sengaja diturunkan agar kompatibel dengan
Dart 3.13.3 obed. Visual Studio yang tidak ada di laptop obed hanya
berpengaruh ke aplikasi Windows, bukan Android.

## Menjalankan di laptop obed (Windows)

Prasyarat: backend Laravel berjalan (lihat `../backend/README.md`),
emulator Android atau HP terhubung (`flutter devices`).

```bat
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run
```

Alamat API bawaan `http://10.0.2.2:8000/api/v1` cocok untuk emulator
Android yang mengakses backend di laptop yang sama. Untuk HP fisik, ganti
dengan IP laptop di jaringan yang sama (backend dijalankan dengan
`php artisan serve --host=0.0.0.0 --port=8000`):

```bat
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
```

Ganti `192.168.1.10` dengan IP laptop obed. Booking membutuhkan backend
dengan `DEV_AUTH_ENABLED=true` di `.env` lokalnya selama Firebase belum ada.

## Struktur kode

```text
lib/
├── main.dart, app.dart, config.dart, format.dart
├── models/      # doctor, doctor_schedule, booking, hospital
├── services/    # api_client, hospital_repository (fallback dummy)
├── data/        # dummy_data (sama dengan seed backend)
└── screens/     # home, doctor_list, doctor_detail, booking_form,
                 # booking_result, login_placeholder
```

Berikutnya: Firebase Auth (F01), profil pasien (F02), Google Maps (F05,
menunggu API key kelompok), pembayaran (F08), tiket SQLite offline (F10),
riwayat + PDF (F14), ulasan (F16).
