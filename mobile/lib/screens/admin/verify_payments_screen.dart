import 'package:flutter/material.dart';

import '../../services/api_client.dart';

class VerifyPaymentsScreen extends StatefulWidget {
  const VerifyPaymentsScreen({super.key});

  @override
  State<VerifyPaymentsScreen> createState() => _VerifyPaymentsScreenState();
}

class _VerifyPaymentsScreenState extends State<VerifyPaymentsScreen> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;
  List<dynamic> _payments = [];

  @override
  void initState() {
    super.initState();
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
    setState(() => _isLoading = true);
    try {
      final res = await _apiClient.get('/admin/payments?status=menunggu_verifikasi');
      setState(() {
        _payments = res as List<dynamic>;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _approvePayment(int paymentId) async {
    try {
      final res = await _apiClient.post('/admin/payments/$paymentId/approve', {});
      if (mounted) {
        final queueNum = res['queue_number'] ?? '-';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Pembayaran disetujui! Booking terkonfirmasi. Nomor Antrean: #$queueNum'),
            backgroundColor: Colors.green,
          ),
        );
        _fetchPayments();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyetujui: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showRejectDialog(int paymentId) {
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Masukkan catatan alasan penolakan (wajib, agar pasien dapat memperbaiki bukti bayar):',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Alasan Penolakan',
                border: OutlineInputBorder(),
                hintText: 'Misal: Bukti transfer tidak terbaca / buram',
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final note = noteCtrl.text.trim();
              if (note.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Catatan penolakan tidak boleh kosong')),
                );
                return;
              }

              try {
                await _apiClient.post(
                  '/admin/payments/$paymentId/reject',
                  {'rejection_note': note},
                );
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pembayaran berhasil ditolak.'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  _fetchPayments();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menolak: $e')),
                  );
                }
              }
            },
            child: const Text('Tolak Pembayaran'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Pembayaran'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _payments.isEmpty
              ? const Center(
                  child: Text(
                    'Tidak ada pembayaran yang menunggu verifikasi.',
                    style: TextStyle(fontSize: 15, color: Colors.grey),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchPayments,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _payments.length,
                    itemBuilder: (context, index) {
                      final payment = _payments[index];
                      final booking = payment['booking'] ?? {};
                      final patient = booking['patient'] ?? {};
                      final doctor = booking['doctor'] ?? {};
                      final docUser = doctor['user'] ?? {};

                      final patientName = patient['name'] ?? 'Pasien';
                      final doctorName = docUser['name'] ?? 'Dokter';
                      final amount = payment['amount'] ?? booking['consultation_fee'] ?? 0;
                      final bankName = payment['bank_name'] ?? 'Bank Transfer';
                      final senderName = payment['sender_name'] ?? '-';
                      final proofUrl = payment['proof_url'];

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
                                  Text(
                                    booking['booking_code'] ?? 'BK-000',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Menunggu Verifikasi',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(),
                              Text('Pasien: $patientName',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              Text('Dokter: $doctorName'),
                              Text(
                                  'Tanggal Janji Temu: ${booking['appointment_date'] ?? '-'}'),
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                      color: Colors.grey.shade300),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Jumlah Transfer: Rp $amount',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    Text('Bank: $bankName'),
                                    Text('Nama Pengirim: $senderName'),
                                    if (proofUrl != null) ...[
                                      const SizedBox(height: 6),
                                      const Row(
                                        children: [
                                          Icon(Icons.image,
                                              size: 16, color: Colors.teal),
                                          SizedBox(width: 4),
                                          Text(
                                            'Bukti Bayar terlampir',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.teal,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      icon: const Icon(Icons.close,
                                          color: Colors.red),
                                      label: const Text('Tolak',
                                          style: TextStyle(color: Colors.red)),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                            color: Colors.red),
                                      ),
                                      onPressed: () =>
                                          _showRejectDialog(payment['id']),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.check,
                                          color: Colors.white),
                                      label: const Text('Setujui'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: () =>
                                          _approvePayment(payment['id']),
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
    );
  }
}
