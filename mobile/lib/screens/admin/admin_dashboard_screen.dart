import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../auth/login_screen.dart';
import 'manage_doctors_screen.dart';
import 'manage_specializations_screen.dart';
import 'verify_payments_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;

  int _totalBookingsToday = 0;
  int _pendingPayments = 0;
  int _confirmedBookingsToday = 0;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final res = await _apiClient.get('/admin/summary');
      setState(() {
        _totalBookingsToday = res['total_bookings_today'] ?? 0;
        _pendingPayments = res['pending_payments'] ?? 0;
        _confirmedBookingsToday = res['confirmed_bookings_today'] ?? 0;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Admin Rumah Sakit'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchSummary,
            tooltip: 'Perbarui Data',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ApiClient.currentUserId = '6';
              ApiClient.currentUserRole = 'pasien';
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Hari Ini',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          'Pembayaran Menunggu',
                          '$_pendingPayments',
                          Icons.pending_actions,
                          Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          'Booking Terkonfirmasi',
                          '$_confirmedBookingsToday',
                          Icons.check_circle_outline,
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryCard(
                    'Total Booking Hari Ini',
                    '$_totalBookingsToday',
                    Icons.calendar_month,
                    Colors.blue,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Menu Pengelolaan Admin',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildMenuTile(
                    title: 'Verifikasi Pembayaran Transfer',
                    subtitle: 'Periksa bukti bayar dan terbitkan nomor antrean',
                    icon: Icons.verified_user_outlined,
                    color: Colors.amber.shade800,
                    badgeCount: _pendingPayments,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const VerifyPaymentsScreen(),
                        ),
                      ).then((_) => _fetchSummary());
                    },
                  ),
                  const SizedBox(height: 8),
                  _buildMenuTile(
                    title: 'Kelola Spesialisasi & Poliklinik',
                    subtitle: 'Tambah dan ubah data poliklinik rumah sakit',
                    icon: Icons.local_hospital_outlined,
                    color: Colors.teal,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) =>
                              const ManageSpecializationsScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _buildMenuTile(
                    title: 'Kelola Dokter & Kuota Jadwal',
                    subtitle: 'Tambah dokter baru dan atur jadwal praktik harian',
                    icon: Icons.people_alt_outlined,
                    color: Colors.indigo,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const ManageDoctorsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    int badgeCount = 0,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: badgeCount > 0
            ? CircleAvatar(
                radius: 12,
                backgroundColor: Colors.red,
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              )
            : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
