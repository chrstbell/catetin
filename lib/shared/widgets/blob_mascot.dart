import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Maskot blob biru dengan telinga bulat, mata besar, dan senyum kecil.
/// Bentuknya sengaja gemuk dan lembut supaya terasa lucu, bukan kaku.
class BlobMascot extends StatelessWidget {
  const BlobMascot({
    super.key,
    this.size = 96,
    this.color = AppPalette.blue,
    this.ink = AppPalette.navy,
    this.face = true,
  });

  final double size;
  final Color color;
  final Color ink;
  final bool face;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BlobPainter(color: color, ink: ink, face: face),
    );
  }
}

class _BlobPainter extends CustomPainter {
  const _BlobPainter({
    required this.color,
    required this.ink,
    required this.face,
  });

  final Color color;
  final Color ink;
  final bool face;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final w = size.width;
    final h = size.height;

    final light = Color.lerp(color, Colors.white, 0.32) ?? color;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [light, color],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Telinga bulat di belakang badan.
    canvas.drawCircle(Offset(w * 0.30, h * 0.24), s * 0.145, paint);
    canvas.drawCircle(Offset(w * 0.70, h * 0.24), s * 0.145, paint);

    // Badan gemuk yang melebar di bawah.
    final body = Path()
      ..moveTo(w * 0.5, h * 0.17)
      ..cubicTo(w * 0.72, h * 0.17, w * 0.85, h * 0.36, w * 0.86, h * 0.60)
      ..cubicTo(w * 0.87, h * 0.84, w * 0.71, h * 0.95, w * 0.50, h * 0.95)
      ..cubicTo(w * 0.29, h * 0.95, w * 0.13, h * 0.84, w * 0.14, h * 0.60)
      ..cubicTo(w * 0.15, h * 0.36, w * 0.28, h * 0.17, w * 0.50, h * 0.17)
      ..close();
    canvas.drawPath(body, paint);

    // Tangan kecil di kedua sisi.
    canvas.drawCircle(Offset(w * 0.13, h * 0.66), s * 0.075, paint);
    canvas.drawCircle(Offset(w * 0.87, h * 0.66), s * 0.075, paint);

    if (!face) return;

    final eyeY = h * 0.49;
    final leftEye = Offset(w * 0.385, eyeY);
    final rightEye = Offset(w * 0.615, eyeY);
    final white = Paint()..color = Colors.white;

    // Putih mata besar.
    canvas.drawOval(
      Rect.fromCenter(center: leftEye, width: s * 0.21, height: s * 0.27),
      white,
    );
    canvas.drawOval(
      Rect.fromCenter(center: rightEye, width: s * 0.21, height: s * 0.27),
      white,
    );

    final pupilPaint = Paint()..color = ink;
    final leftPupil = leftEye.translate(s * 0.012, s * 0.02);
    final rightPupil = rightEye.translate(-s * 0.012, s * 0.02);
    canvas.drawOval(
      Rect.fromCenter(
        center: leftPupil,
        width: s * 0.095,
        height: s * 0.125,
      ),
      pupilPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: rightPupil,
        width: s * 0.095,
        height: s * 0.125,
      ),
      pupilPaint,
    );

    final glint = Paint()..color = Colors.white.withValues(alpha: 0.95);
    canvas.drawCircle(
      leftPupil.translate(-s * 0.022, -s * 0.036),
      s * 0.024,
      glint,
    );
    canvas.drawCircle(
      rightPupil.translate(-s * 0.022, -s * 0.036),
      s * 0.024,
      glint,
    );

    // Pipi merona lembut.
    final blush = Paint()..color = Colors.white.withValues(alpha: 0.30);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.27, h * 0.64),
        width: s * 0.12,
        height: s * 0.06,
      ),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.73, h * 0.64),
        width: s * 0.12,
        height: s * 0.06,
      ),
      blush,
    );

    // Senyum kecil.
    final smile = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.018
      ..strokeCap = StrokeCap.round;
    final mouth = Path()
      ..moveTo(w * 0.455, h * 0.655)
      ..quadraticBezierTo(w * 0.5, h * 0.71, w * 0.545, h * 0.655);
    canvas.drawPath(mouth, smile);
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.ink != ink ||
      oldDelegate.face != face;
}
