import 'package:flutter/material.dart';

import '../../services/api_client.dart';

class MedicalRecordFormScreen extends StatefulWidget {
  final int bookingId;
  final String patientName;
  final Map<String, dynamic>? existingRecord;

  const MedicalRecordFormScreen({
    super.key,
    required this.bookingId,
    required this.patientName,
    this.existingRecord,
  });

  @override
  State<MedicalRecordFormScreen> createState() =>
      _MedicalRecordFormScreenState();
}

class _MedicalRecordFormScreenState extends State<MedicalRecordFormScreen> {
  final ApiClient _apiClient = ApiClient();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _diagnosisController;
  late TextEditingController _treatmentController;
  late TextEditingController _prescriptionController;
  late TextEditingController _notesController;

  bool _isSaving = false;
  bool _completeExamination = true;

  @override
  void initState() {
    super.initState();
    final rec = widget.existingRecord ?? {};
    _diagnosisController =
        TextEditingController(text: rec['diagnosis'] ?? '');
    _treatmentController =
        TextEditingController(text: rec['treatment'] ?? '');
    _prescriptionController =
        TextEditingController(text: rec['prescription'] ?? '');
    _notesController = TextEditingController(text: rec['notes'] ?? '');
  }

  @override
  void dispose() {
    _diagnosisController.dispose();
    _treatmentController.dispose();
    _prescriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final payload = {
        'diagnosis': _diagnosisController.text.trim(),
        'treatment': _treatmentController.text.trim(),
        'prescription': _prescriptionController.text.trim(),
        'notes': _notesController.text.trim(),
        'complete_examination': _completeExamination,
      };

      await _apiClient.put(
        '/doctor/bookings/${widget.bookingId}/medical-record',
        payload,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hasil pemeriksaan medis berhasil disimpan!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan rekam medis: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Rekam Medis: ${widget.patientName}'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _diagnosisController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Diagnosis Dokter (Wajib)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.healing),
                ),
                validator: (v) => v == null || v.isEmpty
                    ? 'Diagnosis tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _treatmentController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Tindakan Medis / Prosedur',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medical_services_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _prescriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Resep Obat & Aturan Pakai',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medication),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan Tambahan untuk Pasien',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note_alt_outlined),
                ),
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                value: _completeExamination,
                title: const Text('Tandai Pemeriksaan Selesai'),
                subtitle: const Text(
                  'Mengubah status booking menjadi Selesai agar pasien dapat mengunduh ringkasan PDF dan memberikan ulasan.',
                  style: TextStyle(fontSize: 12),
                ),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _completeExamination = val;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveRecord,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Simpan Rekam Medis',
                          style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
