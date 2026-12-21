import 'package:flutter/material.dart';

import '../format.dart';
import '../models/doctor.dart';
import '../models/doctor_schedule.dart';
import '../services/api_client.dart';
import '../services/hospital_repository.dart';
import 'booking_result_screen.dart';

class BookingFormScreen extends StatefulWidget {
  final HospitalRepository repository;
  final Doctor doctor;
  final DoctorSchedule schedule;
  final DateTime date;

  const BookingFormScreen({
    super.key,
    required this.repository,
    required this.doctor,
    required this.schedule,
    required this.date,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _complaintController = TextEditingController();
  bool _submitting = false;
  String? _error;

  static const Color primaryTeal = Color(0xFF005E53);

  @override
  void dispose() {
    _complaintController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final booking = await widget.repository.createBooking(
        doctorId: widget.doctor.id,
        scheduleId: widget.schedule.id,
        date: widget.date,
        complaint: _complaintController.text.trim(),
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => BookingResultScreen(booking: booking),
        ),
      );
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error =
          'Tidak dapat terhubung ke server. Pastikan backend Laravel berjalan '
              'dan alamat API benar, lalu coba lagi.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF8),
      appBar: AppBar(
        title: const Text('Booking Janji Temu'),
        backgroundColor: const Color(0xFFF6FAF8),
        foregroundColor: const Color(0xFF181D1B),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Clean Summary Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E9E7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: const Color(0xFFD4F8EF),
                      child: const Icon(
                        Icons.person,
                        color: Color(0xFF003730),
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.doctor.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF181D1B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.doctor.specialization ?? 'Poli Umum'} • ${formatTanggal(widget.date)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF3E4946),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: Color(0xFFE5E9E7)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Jam Praktik',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF3E4946),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.schedule.startTime} - ${widget.schedule.endTime}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF181D1B),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Biaya Konsultasi',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF3E4946),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatRupiah(widget.doctor.consultationFee),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: primaryTeal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4F2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person_pin,
                          color: primaryTeal, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pasien: Mode Pengembangan (ID: ${ApiClient.currentUserId})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF181D1B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Keluhan Field
          const Text(
            'Keluhan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3E4946),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _complaintController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Tuliskan keluhan atau gejala yang Anda rasakan (opsional)',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],

          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryTeal,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              child: _submitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Buat Booking',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
