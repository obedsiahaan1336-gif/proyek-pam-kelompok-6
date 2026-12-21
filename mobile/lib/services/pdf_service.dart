import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  static Future<void> generateAndPrintMedicalSummary(
      Map<String, dynamic> bookingData) async {
    final pdf = pw.Document();

    final doctor = bookingData['doctor'] ?? {};
    final docUser = doctor['user'] ?? {};
    final spec = doctor['specialization'] ?? {};
    final patient = bookingData['patient'] ?? {};
    final medRecord = bookingData['medical_record'] ?? {};

    final hospitalName = 'Rumah Sakit Aman dan Damai';
    final hospitalAddress = 'Jl. Contoh Sehat No. 6, Kota Dummy';

    final doctorName = docUser['name'] ?? doctor['name'] ?? 'dr. Andini Dummy';
    final specName = spec['name'] ?? 'Umum';
    final patientName = patient['name'] ?? 'Pasien Dummy';
    final patientNik = patient['nik'] ?? '-';
    final appointmentDate = bookingData['appointment_date'] ?? '-';
    final bookingCode = bookingData['booking_code'] ?? 'BK-000';

    final diagnosis = medRecord['diagnosis'] ?? 'Tidak dicatat';
    final treatment = medRecord['treatment'] ?? 'Tidak ada';
    final prescription = medRecord['prescription'] ?? 'Tidak ada';
    final notes = medRecord['notes'] ?? '-';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          hospitalName,
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.teal,
                          ),
                        ),
                        pw.Text(hospitalAddress,
                            style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                    pw.Text(
                      'RINGKASAN MEDIS',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.teal900,
                      ),
                    ),
                  ],
                ),
                pw.Divider(thickness: 1.5, color: PdfColors.teal),
                pw.SizedBox(height: 12),
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.teal50,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    children: [
                      _pwRow('Kode Booking:', bookingCode),
                      _pwRow('Tanggal Pemeriksaan:', appointmentDate),
                      _pwRow('Dokter Pemeriksa:', '$doctorName ($specName)'),
                      _pwRow('Nama Pasien:', patientName),
                      _pwRow('NIK Pasien:', patientNik),
                    ],
                  ),
                ),
                pw.SizedBox(height: 16),
                pw.Text(
                  'Hasil Pemeriksaan Medis',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.teal,
                  ),
                ),
                pw.SizedBox(height: 8),
                _pwSection('Diagnosis Dokter', diagnosis),
                pw.SizedBox(height: 8),
                _pwSection('Tindakan Medis / Prosedur', treatment),
                pw.SizedBox(height: 8),
                _pwSection('Resep Obat & Aturan Pakai', prescription),
                pw.SizedBox(height: 8),
                _pwSection('Catatan Dokter', notes),
                pw.Spacer(),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Dokumen resmi diterbitkan oleh RS Aman dan Damai.',
                      style: const pw.TextStyle(
                          fontSize: 9, color: PdfColors.grey700),
                    ),
                    pw.Text(
                      'Tanggal Cetak: ${DateTime.now().toString().split(' ').first}',
                      style: const pw.TextStyle(
                          fontSize: 9, color: PdfColors.grey700),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Ringkasan_Medis_$bookingCode.pdf',
    );
  }

  static pw.Widget _pwRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          pw.Text(value,
              style:
                  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget _pwSection(String title, String content) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.teal800,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(content, style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }
}
