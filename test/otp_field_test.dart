import 'package:duit_bulanan/core/storage_info.dart';
import 'package:duit_bulanan/shared/widgets/otp_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('OTP punya enam kotak terpisah dan mengirim kode lengkap', (
    tester,
  ) async {
    String? completed;
    final changes = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OtpField(
            autofocus: false,
            onChanged: changes.add,
            onCompleted: (value) => completed = value,
          ),
        ),
      ),
    );
    await tester.pump();

    for (var index = 0; index < 6; index++) {
      expect(find.byKey(ValueKey('otp-box-$index')), findsOneWidget);
    }

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();

    expect(changes, contains('123456'));
    expect(completed, '123456');
  });

  testWidgets('OTP bisa mengikuti panjang kode 8 digit', (tester) async {
    String? completed;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OtpField(
            length: 8,
            autofocus: false,
            onCompleted: (value) => completed = value,
          ),
        ),
      ),
    );
    await tester.pump();

    for (var index = 0; index < 8; index++) {
      expect(find.byKey(ValueKey('otp-box-$index')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('otp-box-8')), findsNothing);

    await tester.enterText(find.byType(TextField), '12345678');
    await tester.pump();

    expect(completed, '12345678');
  });

  test('format ukuran penyimpanan memakai satuan yang masuk akal', () {
    expect(formatStorageSize(0), '0 B');
    expect(formatStorageSize(1536), '1,5 KB');
    expect(formatStorageSize(12 * 1024 * 1024), '12 MB');
    expect(formatStorageSize(13002342), '12,4 MB');
    expect(formatStorageSize(2 * 1024 * 1024 * 1024), '2 GB');
  });
}
