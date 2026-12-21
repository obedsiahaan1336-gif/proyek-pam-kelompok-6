class DoctorSchedule {
  final int id;
  final int doctorId;
  final int dayOfWeek; // ISO 1=Senin .. 7=Minggu
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final int quota;
  final int remainingQuota;

  const DoctorSchedule({
    required this.id,
    required this.doctorId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.quota,
    required this.remainingQuota,
  });

  factory DoctorSchedule.fromJson(Map<String, dynamic> json) {
    return DoctorSchedule(
      id: json['id'] as int,
      doctorId: json['doctor_id'] as int? ?? 0,
      dayOfWeek: json['day_of_week'] as int,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      quota: json['quota'] as int,
      remainingQuota: json['remaining_quota'] as int? ?? json['quota'] as int,
    );
  }
}
