import 'package:flutter/material.dart';

import '../format.dart';
import '../models/doctor.dart';
import '../models/doctor_schedule.dart';
import '../services/hospital_repository.dart';
import 'booking_form_screen.dart';

class DoctorDetailScreen extends StatefulWidget {
  final HospitalRepository repository;
  final Doctor doctor;

  const DoctorDetailScreen({
    super.key,
    required this.repository,
    required this.doctor,
  });

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  late Future<FetchResult<List<DoctorSchedule>>> _schedules;

  static const Color primaryTeal = Color(0xFF005E53);

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _schedules = widget.repository.fetchSchedules(widget.doctor.id, _date);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _load();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF8),
      appBar: AppBar(
        title: const Text('Detail Dokter'),
        backgroundColor: const Color(0xFFF6FAF8),
        foregroundColor: const Color(0xFF181D1B),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Clean Doctor Profile Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E9E7)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: const Color(0xFFD4F8EF),
                  child: const Icon(
                    Icons.person,
                    color: Color(0xFF003730),
                    size: 36,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4F8EF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          doctor.specialization ?? 'Poli Umum',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF003730),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        doctor.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF181D1B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Biaya konsultasi: ${formatRupiah(doctor.consultationFee)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: primaryTeal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Date Selection Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pilih Tanggal',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3E4946),
                ),
              ),
              InkWell(
                onTap: _pickDate,
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 16, color: primaryTeal),
                    const SizedBox(width: 4),
                    Text(
                      formatTanggal(_date),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Date Strip Chips
          SizedBox(
            height: 64,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              itemBuilder: (context, index) {
                final dateItem =
                    DateTime.now().add(Duration(days: index + 1));
                final isSelected = dateItem.day == _date.day &&
                    dateItem.month == _date.month;

                final dayNames = [
                  'Sen',
                  'Sel',
                  'Rab',
                  'Kam',
                  'Jum',
                  'Sab',
                  'Ming'
                ];
                final dayName = dayNames[dateItem.weekday - 1];

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _date = dateItem;
                        _load();
                      });
                    },
                    child: Container(
                      width: 60,
                      decoration: BoxDecoration(
                        color: isSelected ? primaryTeal : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? primaryTeal
                              : const Color(0xFFE5E9E7),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            dayName,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white70
                                  : const Color(0xFF3E4946),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${dateItem.day}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF181D1B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Practice Time Slot Section
          const Text(
            'Jadwal Praktik',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3E4946),
            ),
          ),
          const SizedBox(height: 12),

          FutureBuilder<FetchResult<List<DoctorSchedule>>>(
            future: _schedules,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final result = snapshot.data!;
              final schedules = result.data;

              if (schedules.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Dokter tidak memiliki jadwal praktik pada tanggal ini.',
                    style: TextStyle(color: Color(0xFF3E4946)),
                  ),
                );
              }

              return Column(
                children: [
                  for (final schedule in schedules)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5E9E7)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${schedule.startTime} - ${schedule.endTime}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF181D1B),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Sisa kuota: ${schedule.remainingQuota} dari ${schedule.quota}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: schedule.remainingQuota > 0
                                      ? const Color(0xFF0F766E)
                                      : Colors.red,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton(
                            onPressed: schedule.remainingQuota <= 0
                                ? null
                                : () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => BookingFormScreen(
                                          repository: widget.repository,
                                          doctor: doctor,
                                          schedule: schedule,
                                          date: _date,
                                        ),
                                      ),
                                    ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryTeal,
                              foregroundColor: Colors.white,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              schedule.remainingQuota <= 0
                                  ? 'Penuh'
                                  : 'Booking',
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
