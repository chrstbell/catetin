import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

/// Maskot blob lucu dengan empat lekuk, mata besar, dan senyum kecil.
class BlobMascot extends StatelessWidget {
  const BlobMascot({
    super.key,
    this.size = 96,
    this.color = AppPalette.coral,
    this.ink = AppPalette.ink,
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
    final c = Offset(s / 2, s / 2);
    final paint = Paint()..color = color;

    final body = Path();
    body.addOval(
      Rect.fromCircle(center: c.translate(0, -s * 0.18), radius: s * 0.235),
    );
    body.addOval(
      Rect.fromCircle(center: c.translate(-s * 0.19, s * 0.01), radius: s * 0.235),
    );
    body.addOval(
      Rect.fromCircle(center: c.translate(s * 0.19, s * 0.01), radius: s * 0.235),
    );
    body.addOval(
      Rect.fromCircle(center: c.translate(0, s * 0.19), radius: s * 0.235),
    );
    body.addOval(Rect.fromCircle(center: c, radius: s * 0.29));
    canvas.drawPath(body, paint);

    if (!face) return;

    final eyeY = c.dy - s * 0.04;
    final eyePaint = Paint()..color = ink;
    final leftEye = Offset(c.dx - s * 0.105, eyeY);
    final rightEye = Offset(c.dx + s * 0.105, eyeY);
    canvas.drawCircle(leftEye, s * 0.072, eyePaint);
    canvas.drawCircle(rightEye, s * 0.072, eyePaint);

    final glint = Paint()..color = Colors.white.withValues(alpha: 0.92);
    canvas.drawCircle(
      leftEye.translate(-s * 0.022, -s * 0.024),
      s * 0.022,
      glint,
    );
    canvas.drawCircle(
      rightEye.translate(-s * 0.022, -s * 0.024),
      s * 0.022,
      glint,
    );

    final blush = Paint()..color = ink.withValues(alpha: 0.14);
    canvas.drawCircle(
      Offset(c.dx - s * 0.225, c.dy + s * 0.055),
      s * 0.032,
      blush,
    );
    canvas.drawCircle(
      Offset(c.dx + s * 0.225, c.dy + s * 0.055),
      s * 0.032,
      blush,
    );

    final smile = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.018
      ..strokeCap = StrokeCap.round;
    final mouth = Path()
      ..moveTo(c.dx - s * 0.045, c.dy + s * 0.075)
      ..quadraticBezierTo(
        c.dx,
        c.dy + s * 0.125,
        c.dx + s * 0.045,
        c.dy + s * 0.075,
      );
    canvas.drawPath(mouth, smile);
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.ink != ink ||
      oldDelegate.face != face;
}
