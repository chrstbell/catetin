/// Helper tanggal/bulan yang dipakai di seluruh aplikasi.
///
/// Semua data transaksi disimpan sebagai tanggal (`date`, tanpa jam) supaya
/// pengelompokan bulan tidak terpengaruh timezone.
DateTime monthStart(DateTime value) => DateTime(value.year, value.month);

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addMonths(DateTime month, int delta) =>
    DateTime(month.year, month.month + delta);

DateTime previousMonth(DateTime month) => addMonths(month, -1);

DateTime nextMonth(DateTime month) => addMonths(month, 1);

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String twoDigits(int value) => value.toString().padLeft(2, '0');

/// Format tanggal untuk kolom `date` Postgres: `2026-12-05`.
String dbDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${twoDigits(value.month)}-${twoDigits(value.day)}';

/// Format hari pertama bulan untuk kolom `date`: `2026-12-01`.
String dbMonth(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${twoDigits(value.month)}-01';

DateTime? parseDbDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return dateOnly(value);
  final parsed = DateTime.tryParse(value.toString());
  return parsed == null ? null : dateOnly(parsed);
}

int daysInMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

/// Sisa hari pada bulan tersebut. Untuk bulan yang sudah lewat hasilnya 0.
int remainingDaysInMonth(DateTime month) {
  final now = DateTime.now();
  if (month.year < now.year ||
      (month.year == now.year && month.month < now.month)) {
    return 0;
  }
  if (month.year > now.year ||
      (month.year == now.year && month.month > now.month)) {
    return daysInMonth(month);
  }
  return daysInMonth(month) - now.day + 1;
}

/// Daftar bulan (terbaru di depan) sebanyak [count] termasuk [anchor].
List<DateTime> recentMonths({int count = 24, DateTime? anchor}) {
  final base = monthStart(anchor ?? DateTime.now());
  return List<DateTime>.generate(count, (index) => addMonths(base, -index));
}
