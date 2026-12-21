import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../services/pdf_service.dart';
import '../booking/reschedule_cancel_dialog.dart';
import '../booking/ticket_screen.dart';
import '../payment/payment_screen.dart';
import 'add_review_dialog.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;
  List<dynamic> _history = [];
  String _activeTab = 'Aktif';

  static const Color primaryTeal = Color(0xFF005E53);

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    setState(() => _isLoading = true);
    try {
      final res = await _apiClient.get('/history');
      setState(() {
        _history = res as List<dynamic>;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeBookings = _history.where((b) {
      final status = b['status'] ?? '';
      return status == 'menunggu_pembayaran' ||
          status == 'menunggu_verifikasi' ||
          status == 'terkonfirmasi' ||
          status == 'diperiksa';
    }).toList();

    final pastBookings = _history.where((b) {
      final status = b['status'] ?? '';
      return status == 'selesai' || status == 'dibatalkan' || status == 'ditolak';
    }).toList();

    final displayedList =
        _activeTab == 'Aktif' ? activeBookings : pastBookings;

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF8),
      appBar: AppBar(
        title: const Text('Janji Temu Saya'),
        backgroundColor: const Color(0xFFF6FAF8),
        foregroundColor: const Color(0xFF181D1B),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Segmented Tab Filter
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F4F2),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _activeTab = 'Aktif'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _activeTab == 'Aktif'
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Aktif (${activeBookings.length})',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: _activeTab == 'Aktif'
                                      ? primaryTeal
                                      : const Color(0xFF3E4946),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _activeTab = 'Riwayat'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: _activeTab == 'Riwayat'
                                    ? Colors.white
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Riwayat (${pastBookings.length})',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: _activeTab == 'Riwayat'
                                      ? primaryTeal
                                      : const Color(0xFF3E4946),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                Expanded(
                  child: displayedList.isEmpty
                      ? Center(
                          child: Text(
                            _activeTab == 'Aktif'
                                ? 'Tidak ada janji temu yang sedang aktif.'
                                : 'Belum ada riwayat janji temu.',
                            style: const TextStyle(color: Color(0xFF3E4946)),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchHistory,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: displayedList.length,
                            itemBuilder: (context, index) {
                              final b = displayedList[index];
                              final doctor = b['doctor'] ?? {};
                              final docUser = doctor['user'] ?? {};
                              final spec = doctor['specialization'] ?? {};
                              final medRecord = b['medical_record'];
                              final review = b['review'];

                              final docName = docUser['name'] ??
                                  doctor['name'] ??
                                  'dr. Dokter';
                              final specName = spec['name'] ?? 'Poli Umum';
                              final status =
                                  b['status'] ?? 'menunggu_pembayaran';
                              final fee = b['consultation_fee'] ?? 0;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border:
                                      Border.all(color: const Color(0xFFE5E9E7)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          b['booking_code'] ?? 'BK-000',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: primaryTeal,
                                          ),
                                        ),
                                        _buildStatusBadge(status),
                                      ],
                                    ),
                                    const Divider(
                                        height: 20, color: Color(0xFFE5E9E7)),
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 22,
                                          backgroundColor:
                                              const Color(0xFFD4F8EF),
                                          child: const Icon(
                                            Icons.person,
                                            color: Color(0xFF003730),
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                docName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                  color: Color(0xFF181D1B),
                                                ),
                                              ),
                                              Text(
                                                '$specName · ${b['appointment_date'] ?? '-'}',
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
                                    if (medRecord != null) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF0F4F2),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Hasil Pemeriksaan:',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: primaryTeal,
                                              ),
                                            ),
                                            Text(
                                              'Diagnosis: ${medRecord['diagnosis'] ?? '-'}',
                                              style: const TextStyle(
                                                  fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 14),

                                    // Action Buttons
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        if (status == 'menunggu_pembayaran')
                                          ElevatedButton.icon(
                                            icon: const Icon(
                                                Icons.credit_card,
                                                size: 16),
                                            label:
                                                const Text('Bayar Sekarang'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFFD97706),
                                              foregroundColor: Colors.white,
                                              shape: const StadiumBorder(),
                                            ),
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      PaymentScreen(
                                                    bookingId: b['id'],
                                                    bookingCode:
                                                        b['booking_code'] ??
                                                            'BK-000',
                                                    amount: double.parse(
                                                        fee.toString()),
                                                    doctorName: docName,
                                                    appointmentDate:
                                                        b['appointment_date'] ??
                                                            '',
                                                  ),
                                                ),
                                              ).then((_) => _fetchHistory());
                                            },
                                          ),
                                        if (status == 'terkonfirmasi' ||
                                            status == 'diperiksa' ||
                                            status == 'selesai')
                                          ElevatedButton.icon(
                                            icon: const Icon(
                                                Icons.confirmation_number,
                                                size: 16),
                                            label:
                                                const Text('Tiket Offline'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: primaryTeal,
                                              foregroundColor: Colors.white,
                                              shape: const StadiumBorder(),
                                            ),
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      TicketScreen(
                                                          bookingData: b),
                                                ),
                                              );
                                            },
                                          ),
                                        if (status == 'selesai')
                                          OutlinedButton.icon(
                                            icon: const Icon(
                                                Icons.picture_as_pdf,
                                                size: 16,
                                                color: Colors.red),
                                            label: const Text('Simpan PDF',
                                                style: TextStyle(
                                                    color: Colors.red,
                                                    fontSize: 12)),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                  color: Colors.red),
                                              shape: const StadiumBorder(),
                                            ),
                                            onPressed: () {
                                              PdfService
                                                  .generateAndPrintMedicalSummary(
                                                      b);
                                            },
                                          ),
                                        if (status == 'selesai' &&
                                            review == null)
                                          OutlinedButton.icon(
                                            icon: const Icon(Icons.star,
                                                size: 16, color: Colors.amber),
                                            label: const Text('Beri Ulasan',
                                                style: TextStyle(
                                                    color: Colors.amber,
                                                    fontSize: 12)),
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                  color: Colors.amber),
                                              shape: const StadiumBorder(),
                                            ),
                                            onPressed: () {
                                              showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    AddReviewDialog(
                                                  bookingId: b['id'],
                                                  doctorName: docName,
                                                  onSuccess: _fetchHistory,
                                                ),
                                              );
                                            },
                                          ),
                                        if (status == 'menunggu_pembayaran' ||
                                            status == 'menunggu_verifikasi' ||
                                            status == 'terkonfirmasi')
                                          TextButton(
                                            onPressed: () {
                                              RescheduleCancelDialog
                                                  .showCancelDialog(
                                                context,
                                                b['id'],
                                                _fetchHistory,
                                              );
                                            },
                                            child: const Text(
                                              'Batalkan',
                                              style: TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 12),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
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

  Widget _buildStatusBadge(String status) {
    Color bg = const Color(0xFFF0F4F2);
    Color fg = const Color(0xFF3E4946);
    String label = status.toUpperCase();

    if (status == 'selesai') {
      bg = const Color(0xFFCCFBF1);
      fg = const Color(0xFF115E59);
      label = 'Selesai';
    } else if (status == 'terkonfirmasi' || status == 'diperiksa') {
      bg = const Color(0xFFD4F8EF);
      fg = const Color(0xFF003730);
      label = status == 'diperiksa' ? 'Sedang Diperiksa' : 'Terkonfirmasi';
    } else if (status == 'menunggu_pembayaran') {
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFF92400E);
      label = 'Menunggu Pembayaran';
    } else if (status == 'menunggu_verifikasi') {
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFF92400E);
      label = 'Menunggu Verifikasi';
    } else if (status == 'dibatalkan' || status == 'ditolak') {
      bg = const Color(0xFFFFDAD6);
      fg = const Color(0xFF93000A);
      label = 'Dibatalkan';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }
}
