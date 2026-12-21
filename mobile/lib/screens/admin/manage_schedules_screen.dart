import 'package:flutter/material.dart';

import '../../services/api_client.dart';

class ManageSchedulesScreen extends StatefulWidget {
  final int doctorId;
  final String doctorName;

  const ManageSchedulesScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  State<ManageSchedulesScreen> createState() => _ManageSchedulesScreenState();
}

class _ManageSchedulesScreenState extends State<ManageSchedulesScreen> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;
  List<dynamic> _schedules = [];

  final Map<int, String> _daysMap = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu',
  };

  @override
  void initState() {
    super.initState();
    _fetchSchedules();
  }

  Future<void> _fetchSchedules() async {
    setState(() => _isLoading = true);
    try {
      final res =
          await _apiClient.get('/doctors/${widget.doctorId}/schedules');
      setState(() {
        _schedules = res as List<dynamic>;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  void _showAddScheduleDialog() {
    int selectedDay = 1;
    final startTimeCtrl = TextEditingController(text: '09:00');
    final endTimeCtrl = TextEditingController(text: '12:00');
    final quotaCtrl = TextEditingController(text: '10');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah Jadwal Praktik'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: selectedDay,
                decoration: const InputDecoration(
                  labelText: 'Hari Praktik',
                  border: OutlineInputBorder(),
                ),
                items: _daysMap.entries.map((e) {
                  return DropdownMenuItem<int>(
                    value: e.key,
                    child: Text(e.value),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() => selectedDay = val);
                  }
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: startTimeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Jam Mulai (HH:MM)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: endTimeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Jam Selesai (HH:MM)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: quotaCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kuota Pasien',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final payload = {
                  'day_of_week': selectedDay,
                  'start_time': startTimeCtrl.text.trim(),
                  'end_time': endTimeCtrl.text.trim(),
                  'quota': int.tryParse(quotaCtrl.text) ?? 10,
                };

                try {
                  await _apiClient.post(
                      '/admin/doctors/${widget.doctorId}/schedules', payload);
                  if (mounted) Navigator.pop(context);
                  _fetchSchedules();
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gagal menambah jadwal: $e')),
                    );
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Jadwal: ${widget.doctorName}'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddScheduleDialog,
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _schedules.isEmpty
              ? const Center(child: Text('Belum ada jadwal praktik.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _schedules.length,
                  itemBuilder: (context, index) {
                    final sch = _schedules[index];
                    final dayName = _daysMap[sch['day_of_week']] ?? 'Hari';
                    final start = sch['start_time'] ?? '';
                    final end = sch['end_time'] ?? '';
                    final quota = sch['quota'] ?? 0;

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal.shade50,
                          child: Text(
                            dayName.substring(0, 3),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.teal,
                            ),
                          ),
                        ),
                        title: Text(
                          '$dayName ($start - $end)',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Kuota Pasien: $quota orang'),
                      ),
                    );
                  },
                ),
    );
  }
}
