/// Konfigurasi aplikasi.
///
/// Base URL API dapat diganti saat menjalankan aplikasi, contoh:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
/// Default 10.0.2.2 adalah alamat host dari emulator Android.
///
/// DEV_USER_ID hanya untuk dev auth sementara di backend selama Firebase
/// Auth belum ada. Ini bukan login sungguhan.
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const String devUserId = String.fromEnvironment(
    'DEV_USER_ID',
    defaultValue: '6', // Pasien Dummy Satu pada seed backend.
  );
}
