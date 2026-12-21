import '../data/dummy_data.dart';
import '../models/booking.dart';
import '../models/doctor.dart';
import '../models/doctor_schedule.dart';
import '../models/hospital.dart';
import 'api_client.dart';

/// Hasil ambil data: [isFallback] true berarti API tidak terjangkau dan data
/// dummy lokal yang ditampilkan (layar wajib menandainya).
class FetchResult<T> {
  final T data;
  final bool isFallback;
  const FetchResult(this.data, {this.isFallback = false});
}

class HospitalRepository {
  final ApiClient _api;

  HospitalRepository({ApiClient? api}) : _api = api ?? ApiClient();

  Future<FetchResult<Hospital>> fetchHospital() async {
    try {
      final data = await _api.get('/hospital');
      return FetchResult(Hospital.fromJson(data as Map<String, dynamic>));
    } catch (_) {
      return const FetchResult(DummyData.hospital, isFallback: true);
    }
  }

  Future<FetchResult<List<Doctor>>> fetchDoctors({String? search}) async {
    try {
      final query = (search == null || search.isEmpty)
          ? ''
          : '?search=${Uri.encodeQueryComponent(search)}';
      final data = await _api.get('/doctors$query') as List<dynamic>;
      return FetchResult(
          data.map((e) => Doctor.fromJson(e as Map<String, dynamic>)).toList());
    } catch (_) {
      final all = DummyData.doctors;
      final filtered = (search == null || search.isEmpty)
          ? all
          : all
              .where((d) => d.name.toLowerCase().contains(search.toLowerCase()))
              .toList();
      return FetchResult(filtered, isFallback: true);
    }
  }

  Future<FetchResult<List<DoctorSchedule>>> fetchSchedules(
      int doctorId, DateTime date) async {
    final dateText = formatDate(date);
    try {
      final data = await _api.get('/doctors/$doctorId/schedules?date=$dateText')
          as List<dynamic>;
      return FetchResult(data
          .map((e) => DoctorSchedule.fromJson(e as Map<String, dynamic>))
          .toList());
    } catch (_) {
      final fallback = DummyData.schedules
          .where((s) => s.doctorId == doctorId && s.dayOfWeek == date.weekday)
          .toList();
      return FetchResult(fallback, isFallback: true);
    }
  }

  /// Booking tidak punya fallback: harus tersimpan di server.
  Future<Booking> createBooking({
    required int doctorId,
    required int scheduleId,
    required DateTime date,
    String? complaint,
  }) async {
    final data = await _api.post('/bookings', {
      'doctor_id': doctorId,
      'schedule_id': scheduleId,
      'appointment_date': formatDate(date),
      if (complaint != null && complaint.isNotEmpty) 'complaint': complaint,
    });
    return Booking.fromJson(data as Map<String, dynamic>);
  }

  static String formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
