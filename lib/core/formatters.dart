import 'package:flutter/services.dart';

const List<String> _months = [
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

const List<String> _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

const List<String> _days = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

/// `1234567` -> `1.234.567`
String formatThousands(num value) {
  final negative = value < 0;
  final digits = value.round().abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '${negative ? '-' : ''}$buffer';
}

/// `1234567` -> `Rp 1.234.567`
String formatRupiah(num value) => 'Rp ${formatThousands(value)}';

String formatSignedRupiah(num value) =>
    value >= 0 ? '+${formatRupiah(value)}' : '-${formatRupiah(value.abs())}';

/// Format ringkas untuk widget/grafik: `Rp 1,2 jt`.
String formatCompactRupiah(num value) {
  final abs = value.abs();
  final sign = value < 0 ? '-' : '';
  if (abs >= 1000000000) {
    return '${sign}Rp ${_trimDecimal(abs / 1000000000)} M';
  }
  if (abs >= 1000000) {
    return '${sign}Rp ${_trimDecimal(abs / 1000000)} jt';
  }
  if (abs >= 1000) {
    return '${sign}Rp ${_trimDecimal(abs / 1000)} rb';
  }
  return '${sign}Rp ${formatThousands(abs)}';
}

String _trimDecimal(num value) {
  final text = value
      .toStringAsFixed(value >= 100 ? 0 : 1)
      .replaceAll('.', ',')
      .replaceAll(',0', '');
  return text;
}

String formatPercent(num value, {int decimals = 1}) {
  final fixed = value.toStringAsFixed(decimals).replaceAll('.', ',');
  return '$fixed%';
}

String formatMonth(DateTime value) =>
    '${_months[value.month - 1]} ${value.year}';

String formatMonthShort(DateTime value) => _shortMonths[value.month - 1];

String formatDate(DateTime value) =>
    '${value.day} ${_shortMonths[value.month - 1]} ${value.year}';

String formatDayHeader(DateTime value) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(value.year, value.month, value.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'Hari ini';
  if (difference == 1) return 'Kemarin';
  return '${_days[value.weekday - 1]}, ${value.day} '
      '${_shortMonths[value.month - 1]}';
}

/// Hanya angka yang tersisa, cocok untuk menyimpan nominal.
int parseAmount(String text) {
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(digits) ?? 0;
}

/// Formatter input nominal dengan pemisah ribuan otomatis.
class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final parsed = int.tryParse(digits);
    if (parsed == null) return oldValue;
    final formatted = formatThousands(parsed);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
