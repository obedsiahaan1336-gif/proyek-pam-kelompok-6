import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../auth/login_screen.dart';
import 'medical_record_form_screen.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;

  String _selectedDate = DateTime.now().toString().split(' ').first;
  List<dynamic> _patients = [];
  Map<String, dynamic>? _doctorInfo;

  @override
  void initState() {
    super.initState();
    _fetchPatients();
  }

  Future<void> _fetchPatients() async {
    setState(() => _isLoading = true);
    try {
      final res = await _apiClient.get('/doctor/bookings?date=$_selectedDate');
      setState(() {
        _doctorInfo = res['doctor'];
        _patients = (res['patients'] as List<dynamic>?) ?? [];
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(int bookingId, String status) async {
    try {
      await _apiClient.patch('/doctor/bookings/$bookingId/status', {'status': status});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Status diperbarui menjadi: $status')),
        );
        _fetchPatients();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui status: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final docUser = _doctorInfo?['user'] ?? {};
    final spec = _doctorInfo?['specialization'] ?? {};
    final docName = docUser['name'] ?? 'dr. Andini Dummy';
    final specName = spec['name'] ?? 'Dokter Umum';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Dokter'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchPatients,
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
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.teal.shade50,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.teal.shade100,
                  child: const Icon(Icons.medical_services,
                      color: Colors.teal, size: 30),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        docName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                      Text('Spesialisasi: $specName'),
                      Text('Tanggal Praktik: $_selectedDate'),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today, color: Colors.teal),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.parse(_selectedDate),
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedDate = picked.toString().split(' ').first;
                      });
                      _fetchPatients();
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _patients.isEmpty
                    ? const Center(
                        child: Text('Tidak ada pasien terkonfirmasi pada tanggal ini.'))
                    : RefreshIndicator(
                        onRefresh: _fetchPatients,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _patients.length,
                          itemBuilder: (context, index) {
                            final b = _patients[index];
                            final patient = b['patient'] ?? {};
                            final queueNum = b['queue_number'] ?? '-';
                            final status = b['status'] ?? 'terkonfirmasi';
                            final complaint = b['complaint'] ?? '-';
                            final medRecord = b['medical_record'];

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(14.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.teal,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            'Antrean #$queueNum',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: status == 'selesai'
                                                ? Colors.green.shade100
                                                : status == 'diperiksa'
                                                    ? Colors.blue.shade100
                                                    : Colors.orange.shade100,
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            status.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: status == 'selesai'
                                                  ? Colors.green
                                                  : status == 'diperiksa'
                                                      ? Colors.blue
                                                      : Colors.orange,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(),
                                    Text(
                                      patient['name'] ?? 'Pasien',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                        'NIK: ${patient['nik'] ?? '-'} | Telepon: ${patient['phone'] ?? '-'}'),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Keluhan: $complaint',
                                      style: TextStyle(
                                          color: Colors.grey.shade800),
                                    ),
                                    if (medRecord != null) ...[
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Diagnosis: ${medRecord['diagnosis'] ?? '-'}',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        if (status == 'terkonfirmasi')
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () => _updateStatus(
                                                  b['id'], 'diperiksa'),
                                              child: const Text('Mulai Periksa'),
                                            ),
                                          ),
                                        if (status == 'terkonfirmasi')
                                          const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            icon: const Icon(Icons.edit_note),
                                            label: Text(medRecord != null
                                                ? 'Edit Hasil'
                                                : 'Isi Hasil Pemeriksaan'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.teal,
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      MedicalRecordFormScreen(
                                                    bookingId: b['id'],
                                                    patientName:
                                                        patient['name'] ??
                                                            'Pasien',
                                                    existingRecord: medRecord,
                                                  ),
                                                ),
                                              ).then((_) => _fetchPatients());
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
