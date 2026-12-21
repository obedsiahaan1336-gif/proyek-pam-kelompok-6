import 'package:flutter_test/flutter_test.dart';
import 'package:rs_aman_damai/app.dart';
import 'package:rs_aman_damai/data/dummy_data.dart';
import 'package:rs_aman_damai/models/booking.dart';
import 'package:rs_aman_damai/models/hospital.dart';
import 'package:rs_aman_damai/services/hospital_repository.dart';

/// Repository palsu: selalu mengembalikan data dummy tanpa jaringan.
class FakeRepository extends HospitalRepository {
  @override
  Future<FetchResult<Hospital>> fetchHospital() async =>
      const FetchResult(DummyData.hospital, isFallback: true);
}

void main() {
  testWidgets('beranda menampilkan nama rumah sakit dan menu cari dokter',
      (tester) async {
    await tester.pumpWidget(RsAmanDamaiApp(repository: FakeRepository()));
    await tester.pumpAndSettle();

    expect(find.text('RS Aman dan Damai'), findsWidgets);
    expect(find.text('Cari Dokter & Booking'), findsOneWidget);
    expect(find.textContaining('data dummy'), findsWidgets);
  });

  test('model booking membaca respons API', () {
    final booking = Booking.fromJson({
      'id': 1,
      'booking_code': 'BK-20261221-0001',
      'status': 'menunggu_pembayaran',
      'doctor_name': 'dr. Andini Dummy',
      'appointment_date': '2026-12-21',
      'consultation_fee': 75000,
    });

    expect(booking.bookingCode, 'BK-20261221-0001');
    expect(booking.statusLabel, 'Menunggu pembayaran');
  });
}
