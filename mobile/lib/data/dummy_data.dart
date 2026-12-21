import '../models/doctor.dart';
import '../models/doctor_schedule.dart';
import '../models/hospital.dart';

/// Data dummy cadangan yang sama dengan seed backend. Dipakai hanya bila API
/// tidak terjangkau, dan layar menandainya jelas sebagai data dummy offline.
class DummyData {
  static const hospital = Hospital(
    name: 'Rumah Sakit Aman dan Damai',
    address: 'Jl. Contoh Sehat No. 6, Kota Dummy',
    latitude: -6.2,
    longitude: 106.8166667,
    phone: '021-0000000',
    email: 'info@rs-aman-damai.example.com',
    description: 'Rumah sakit fiktif untuk Tugas Besar PAM Kelompok 6.',
  );

  static const doctors = <Doctor>[
    Doctor(
        id: 1,
        name: 'dr. Andini Dummy',
        specializationId: 1,
        specialization: 'Umum',
        consultationFee: 75000,
        bio: 'Dokter umum dummy untuk demo.'),
    Doctor(
        id: 2,
        name: 'dr. Budi Dummy',
        specializationId: 2,
        specialization: 'Anak',
        consultationFee: 100000,
        bio: 'Dokter anak dummy untuk demo.'),
    Doctor(
        id: 3,
        name: 'dr. Citra Dummy',
        specializationId: 3,
        specialization: 'Penyakit Dalam',
        consultationFee: 150000,
        bio: 'Dokter penyakit dalam dummy.'),
    Doctor(
        id: 4,
        name: 'dr. Dimas Dummy',
        specializationId: 5,
        specialization: 'Gigi',
        consultationFee: 90000,
        bio: 'Dokter gigi dummy untuk demo.'),
  ];

  static const schedules = <DoctorSchedule>[
    DoctorSchedule(
        id: 1,
        doctorId: 1,
        dayOfWeek: 1,
        startTime: '09:00',
        endTime: '12:00',
        quota: 10,
        remainingQuota: 10),
    DoctorSchedule(
        id: 2,
        doctorId: 1,
        dayOfWeek: 3,
        startTime: '09:00',
        endTime: '12:00',
        quota: 10,
        remainingQuota: 10),
    DoctorSchedule(
        id: 3,
        doctorId: 1,
        dayOfWeek: 5,
        startTime: '13:00',
        endTime: '16:00',
        quota: 8,
        remainingQuota: 8),
    DoctorSchedule(
        id: 4,
        doctorId: 2,
        dayOfWeek: 2,
        startTime: '08:00',
        endTime: '11:00',
        quota: 12,
        remainingQuota: 12),
    DoctorSchedule(
        id: 5,
        doctorId: 2,
        dayOfWeek: 4,
        startTime: '08:00',
        endTime: '11:00',
        quota: 12,
        remainingQuota: 12),
    DoctorSchedule(
        id: 6,
        doctorId: 3,
        dayOfWeek: 1,
        startTime: '10:00',
        endTime: '14:00',
        quota: 6,
        remainingQuota: 6),
    DoctorSchedule(
        id: 7,
        doctorId: 3,
        dayOfWeek: 3,
        startTime: '10:00',
        endTime: '14:00',
        quota: 6,
        remainingQuota: 6),
    DoctorSchedule(
        id: 8,
        doctorId: 4,
        dayOfWeek: 6,
        startTime: '09:00',
        endTime: '13:00',
        quota: 10,
        remainingQuota: 10),
  ];
}
