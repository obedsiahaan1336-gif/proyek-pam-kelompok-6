import 'package:flutter/material.dart';

import '../../services/api_client.dart';

class RescheduleCancelDialog {
  static void showCancelDialog(
      BuildContext context, int bookingId, VoidCallback onSuccess) {
    final reasonCtrl = TextEditingController();
    final ApiClient apiClient = ApiClient();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Janji Temu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pembatalan hanya dapat dilakukan paling lambat H-1 sebelum hari pemeriksaan.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Alasan Pembatalan (Opsional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              try {
                await apiClient.post(
                  '/bookings/$bookingId/cancel',
                  {'reason': reasonCtrl.text.trim()},
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Booking berhasil dibatalkan. Kuota telah dikembalikan.'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  onSuccess();
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal membatalkan: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Batalkan Booking'),
          ),
        ],
      ),
    );
  }
}
