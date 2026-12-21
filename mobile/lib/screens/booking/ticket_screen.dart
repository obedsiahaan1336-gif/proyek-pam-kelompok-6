import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../helpers/database_helper.dart';

class TicketScreen extends StatefulWidget {
  final Map<String, dynamic> bookingData;

  const TicketScreen({super.key, required this.bookingData});

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  Map<String, dynamic>? _ticketData;

  @override
  void initState() {
    super.initState();
    _processAndSaveTicket();
  }

  Future<void> _processAndSaveTicket() async {
    final b = widget.bookingData;
    final doctor = b['doctor'] ?? {};
    final docUser = doctor['user'] ?? {};
    final spec = doctor['specialization'] ?? {};
    final schedule = b['schedule'] ?? {};

    final ticketMap = {
      'booking_id': b['id'],
      'booking_code': b['booking_code'] ?? 'BK-000',
      'queue_number': b['queue_number'] ?? 1,
      'patient_name': b['patient']?['name'] ?? 'Pasien',
      'doctor_name': docUser['name'] ?? doctor['name'] ?? 'Dokter',
      'specialization_name': spec['name'] ?? 'Spesialisasi',
      'appointment_date': b['appointment_date'] ?? '',
      'time_range':
          '${schedule['start_time'] ?? '09:00'} - ${schedule['end_time'] ?? '12:00'}',
      'status': b['status'] ?? 'terkonfirmasi',
      'hospital_name': 'Rumah Sakit Aman dan Damai',
      'hospital_address': 'Jl. Contoh Sehat No. 6, Kota Dummy',
      'updated_at': DateTime.now().toIso8601String(),
    };

    await DatabaseHelper.instance.saveTicket(ticketMap);

    setState(() {
      _ticketData = ticketMap;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = _ticketData ?? {};
    final bookingCode = t['booking_code'] ?? 'BK-000';
    final queueNumber = t['queue_number'] ?? '-';
    final doctorName = t['doctor_name'] ?? 'Dokter';
    final specName = t['specialization_name'] ?? 'Spesialisasi';
    final date = t['appointment_date'] ?? '-';
    final timeRange = t['time_range'] ?? '-';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiket Booking Janji Temu'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Icon(Icons.local_hospital,
                        size: 40, color: Colors.teal),
                    const SizedBox(height: 6),
                    Text(
                      t['hospital_name'] ?? 'Rumah Sakit Aman dan Damai',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                    Text(
                      t['hospital_address'] ?? 'Jl. Contoh Sehat No. 6',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const Divider(height: 24),
                    const Text(
                      'NOMOR ANTREAN',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '#$queueNumber',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                    const SizedBox(height: 16),
                    QrImageView(
                      data: bookingCode,
                      version: QrVersions.auto,
                      size: 160.0,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bookingCode,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const Divider(height: 24),
                    _buildInfoRow('Dokter:', doctorName),
                    _buildInfoRow('Spesialisasi:', specName),
                    _buildInfoRow('Tanggal:', date),
                    _buildInfoRow('Waktu Praktik:', timeRange),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.offline_pin, color: Colors.teal, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tiket ini tersimpan di SQLite lokal HP Anda & dapat dibuka offline saat di RS.',
                              style:
                                  TextStyle(fontSize: 11, color: Colors.teal),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
