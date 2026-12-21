import 'package:flutter/material.dart';

import '../format.dart';
import '../models/booking.dart';

class BookingResultScreen extends StatelessWidget {
  final Booking booking;

  const BookingResultScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Berhasil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 72),
          const SizedBox(height: 16),
          Text(
            booking.bookingCode,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Chip(label: Text(booking.statusLabel)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dokter: ${booking.doctorName ?? '-'}'),
                  Text('Spesialisasi: ${booking.specialization ?? '-'}'),
                  Text('Tanggal: ${booking.appointmentDate}'),
                  if (booking.startTime != null)
                    Text('Jam: ${booking.startTime} - ${booking.endTime}'),
                  if (booking.complaint != null)
                    Text('Keluhan: ${booking.complaint}'),
                  if (booking.consultationFee != null)
                    Text(
                        'Biaya konsultasi: ${formatRupiah(booking.consultationFee!)}'),
                  if (booking.paymentDeadline != null)
                    Text('Batas pembayaran: ${booking.paymentDeadline}'),
                  const SizedBox(height: 8),
                  const Text(
                    'Langkah berikutnya: unggah bukti transfer agar Admin '
                    'memverifikasi pembayaran dan menerbitkan nomor antrean. '
                    'Fitur pembayaran menyusul pada tahap berikutnya.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('Kembali ke beranda'),
          ),
        ],
      ),
    );
  }
}
