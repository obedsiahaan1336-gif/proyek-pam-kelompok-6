class Booking {
  final int id;
  final String bookingCode;
  final String status;
  final String? doctorName;
  final String? specialization;
  final String appointmentDate;
  final String? startTime;
  final String? endTime;
  final String? complaint;
  final int? queueNumber;
  final double? consultationFee;
  final String? paymentDeadline;

  const Booking({
    required this.id,
    required this.bookingCode,
    required this.status,
    this.doctorName,
    this.specialization,
    required this.appointmentDate,
    this.startTime,
    this.endTime,
    this.complaint,
    this.queueNumber,
    this.consultationFee,
    this.paymentDeadline,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as int,
      bookingCode: json['booking_code'] as String,
      status: json['status'] as String,
      doctorName: json['doctor_name'] as String?,
      specialization: json['specialization'] as String?,
      appointmentDate: json['appointment_date'] as String,
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      complaint: json['complaint'] as String?,
      queueNumber: json['queue_number'] as int?,
      consultationFee: (json['consultation_fee'] as num?)?.toDouble(),
      paymentDeadline: json['payment_deadline'] as String?,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'menunggu_pembayaran':
        return 'Menunggu pembayaran';
      case 'menunggu_verifikasi':
        return 'Menunggu verifikasi';
      case 'terkonfirmasi':
        return 'Terkonfirmasi';
      case 'diperiksa':
        return 'Sedang diperiksa';
      case 'selesai':
        return 'Selesai';
      case 'ditolak':
        return 'Ditolak';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status;
    }
  }
}
