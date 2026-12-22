import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/hospital_repository.dart';
import '../admin/admin_dashboard_screen.dart';
import '../doctor/doctor_home_screen.dart';
import '../home_screen.dart';
import 'login_screen.dart';

/// Beranda sesuai role yang ditentukan server (bukan pilihan klien).
Widget homeForRole(String role, {HospitalRepository? repository}) {
  switch (role) {
    case 'admin':
      return const AdminDashboardScreen();
    case 'dokter':
      return const DoctorHomeScreen();
    default:
      return HomeScreen(repository: repository);
  }
}

/// Pintu masuk aplikasi: pulihkan sesi Firebase tersimpan, kalau tidak ada
/// tampilkan layar login.
class AuthGate extends StatelessWidget {
  final HospitalRepository? repository;
  const AuthGate({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthSession?>(
      future: AuthService.instance.restoreSession(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final session = snapshot.data;
        if (session == null) return const LoginScreen();
        return homeForRole(session.role, repository: repository);
      },
    );
  }
}