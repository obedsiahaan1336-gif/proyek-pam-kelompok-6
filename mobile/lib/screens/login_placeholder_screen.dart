import 'package:flutter/material.dart';

/// Layar login sementara. Firebase Authentication (F01) belum terpasang
/// karena google-services.json kelompok belum ada, jadi aplikasi berjalan
/// dalam mode pengembangan dengan pasien dummy dari seed backend.
class LoginPlaceholderScreen extends StatelessWidget {
  const LoginPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.local_hospital, size: 72),
            const SizedBox(height: 16),
            Text(
              'Login Firebase belum aktif',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Aplikasi ini masih dalam tahap pengembangan. Registrasi dan '
              'login email/password memakai Firebase Authentication akan '
              'diaktifkan setelah berkas google-services.json kelompok '
              'tersedia. Untuk sekarang aplikasi memakai akun pasien dummy '
              '(Pasien Dummy Satu) dari seed backend.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Kembali ke beranda'),
            ),
          ],
        ),
      ),
    );
  }
}
