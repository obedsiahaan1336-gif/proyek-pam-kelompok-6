const _dayNames = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu'
];
const _monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String dayName(int isoWeekday) => _dayNames[isoWeekday - 1];

String formatTanggal(DateTime date) =>
    '${dayName(date.weekday)}, ${date.day} ${_monthNames[date.month - 1]} ${date.year}';

String formatRupiah(double value) {
  final digits = value.round().toString();
  final buffer = StringBuffer('Rp');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
