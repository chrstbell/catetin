import 'package:duit_bulanan/core/formatters.dart';
import 'package:duit_bulanan/core/month_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatRupiah memakai pemisah ribuan', () {
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(1500), 'Rp 1.500');
    expect(formatRupiah(1234567), 'Rp 1.234.567');
    expect(formatSignedRupiah(-250000), '-Rp 250.000');
    expect(formatSignedRupiah(250000), '+Rp 250.000');
  });

  test('formatCompactRupiah meringkas nominal besar', () {
    expect(formatCompactRupiah(1500000), 'Rp 1,5 jt');
    expect(formatCompactRupiah(2000000000), 'Rp 2 M');
  });

  test('helper bulan berjalan dengan benar', () {
    final february = DateTime(2026, 2, 10);
    expect(dbMonth(february), '2026-02-01');
    expect(previousMonth(monthStart(february)), DateTime(2026, 1, 1));
    expect(daysInMonth(february), 28);
    expect(addMonths(DateTime(2026, 12, 1), 1), DateTime(2027, 1, 1));
  });

  test('parseAmount mengabaikan karakter non-angka', () {
    expect(parseAmount('Rp 1.234.000'), 1234000);
    expect(parseAmount(''), 0);
  });
}
