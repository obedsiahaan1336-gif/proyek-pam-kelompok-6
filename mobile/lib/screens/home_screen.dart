import 'package:flutter/material.dart';

import '../models/hospital.dart';
import '../services/api_client.dart';
import '../services/hospital_repository.dart';
import 'admin/admin_dashboard_screen.dart';
import 'auth/login_screen.dart';
import 'doctor/doctor_home_screen.dart';
import 'doctor_list_screen.dart';
import 'history/history_screen.dart';
import 'hospital/hospital_location_screen.dart';
import 'profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final HospitalRepository repository;

  HomeScreen({super.key, HospitalRepository? repository})
      : repository = repository ?? HospitalRepository();

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<FetchResult<Hospital>> _hospital;
  int _bottomNavIndex = 0;

  static const Color primaryTeal = Color(0xFF005E53);
  static const Color primarySoft = Color(0xFFD4F8EF);
  static const Color surfaceBg = Color(0xFFF6FAF8);

  @override
  void initState() {
    super.initState();
    _hospital = widget.repository.fetchHospital();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // Minimalist Open Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: primaryTeal,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.local_hospital,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FutureBuilder<FetchResult<Hospital>>(
                          future: _hospital,
                          builder: (context, snapshot) {
                            final name = snapshot.data?.data.name ??
                                'RS Aman dan Damai';
                            final address = snapshot.data?.data.address ??
                                'Jl. Contoh Sehat No. 6';
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF181D1B),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  address,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF3E4946),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.login, size: 18, color: primaryTeal),
                      label: const Text('Masuk',
                          style: TextStyle(
                              color: primaryTeal,
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen()),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.person_outline,
                          color: Color(0xFF181D1B)),
                      tooltip: 'Profil Pasien',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const ProfileScreen()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Hero CTA Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryTeal,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Layanan Rawat Jalan',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Buat janji temu dokter lebih cepat tanpa antre',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.search, size: 18),
                        label: const Text('Cari Dokter'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: primaryTeal,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          elevation: 0,
                        ),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DoctorListScreen(
                                repository: widget.repository),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const HistoryScreen()),
                        ),
                        child: const Row(
                          children: [
                            Text(
                              'Tiket Saya',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.arrow_forward,
                                color: Colors.white, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Layanan Utama Pasien
            const Text(
              'Layanan Pasien',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3E4946),
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                _buildServiceCard(
                  title: 'Cari Dokter &\nBooking',
                  icon: Icons.medical_services_outlined,
                  iconBg: const Color(0xFFD4F8EF),
                  iconColor: const Color(0xFF003730),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          DoctorListScreen(repository: widget.repository),
                    ),
                  ),
                ),
                _buildServiceCard(
                  title: 'Riwayat &\nTiket Offline',
                  icon: Icons.confirmation_number_outlined,
                  iconBg: const Color(0xFFDBEAFE),
                  iconColor: const Color(0xFF1E40AF),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const HistoryScreen(),
                    ),
                  ),
                ),
                _buildServiceCard(
                  title: 'Lokasi &\nRute RS',
                  icon: Icons.location_on_outlined,
                  iconBg: const Color(0xFFCCFBF1),
                  iconColor: const Color(0xFF115E59),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => HospitalLocationScreen(
                          repository: widget.repository),
                    ),
                  ),
                ),
                _buildServiceCard(
                  title: 'Profil\nPasien',
                  icon: Icons.badge_outlined,
                  iconBg: const Color(0xFFFEF3C7),
                  iconColor: const Color(0xFF92400E),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ProfileScreen(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Akses Peran & Autentikasi
            const Text(
              'Akses Peran & Autentikasi',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3E4946),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E9E7)),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFD4F8EF),
                      child: Icon(Icons.login, color: Color(0xFF003730)),
                    ),
                    title: const Text(
                      'Masuk / Registrasi Akun Baru',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: const Text(
                      'Masuk ke akun Anda atau daftar pasien baru',
                      style: TextStyle(fontSize: 12, color: Color(0xFF3E4946)),
                    ),
                    trailing: const Icon(Icons.chevron_right,
                        color: Color(0xFF3E4946)),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFF0F4F2),
                      child: Icon(Icons.admin_panel_settings_outlined,
                          color: Color(0xFF3E4946)),
                    ),
                    title: const Text(
                      'Panel Admin Rumah Sakit',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: const Text(
                      'Kelola dokter, kuota jadwal & verifikasi bayar',
                      style: TextStyle(fontSize: 12, color: Color(0xFF3E4946)),
                    ),
                    trailing: const Icon(Icons.chevron_right,
                        color: Color(0xFF3E4946)),
                    onTap: () {
                      ApiClient.currentUserId = '1';
                      ApiClient.currentUserRole = 'admin';
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminDashboardScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFF0F4F2),
                      child: Icon(Icons.medical_services_outlined,
                          color: Color(0xFF3E4946)),
                    ),
                    title: const Text(
                      'Dashboard Dokter Medis',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: const Text(
                      'Pantau jadwal praktik, antrean & rekam medis',
                      style: TextStyle(fontSize: 12, color: Color(0xFF3E4946)),
                    ),
                    trailing: const Icon(Icons.chevron_right,
                        color: Color(0xFF3E4946)),
                    onTap: () {
                      ApiClient.currentUserId = '2';
                      ApiClient.currentUserRole = 'dokter';
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DoctorHomeScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomNavIndex,
        selectedItemColor: primaryTeal,
        unselectedItemColor: const Color(0xFF3E4946),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 8,
        onTap: (index) {
          setState(() => _bottomNavIndex = index);
          if (index == 1) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    DoctorListScreen(repository: widget.repository),
              ),
            );
          } else if (index == 2) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            );
          } else if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medical_services_outlined),
            activeIcon: Icon(Icons.medical_services),
            label: 'Dokter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Janji Temu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard({
    required String title,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E9E7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF181D1B),
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
