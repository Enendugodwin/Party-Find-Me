import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

enum FinderMode { map, radar, find }

extension FinderModeLabel on FinderMode {
  String get label => switch (this) {
        FinderMode.map => 'Map',
        FinderMode.radar => 'Radar',
        FinderMode.find => 'Find',
      };
}

/// Hand-drawn tab icons for the finding modes.
class NavIconPainter extends CustomPainter {
  const NavIconPainter(this.mode, this.color, {this.accent});

  final FinderMode mode;
  final Color color;
  final Color? accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final c = Offset(size.width / 2, size.height / 2);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = accent ?? color;

    switch (mode) {
      case FinderMode.map:
        // A folded map with a route across it.
        final outline = Path()
          ..moveTo(c.dx - s * 0.4, c.dy - s * 0.28)
          ..lineTo(c.dx - s * 0.13, c.dy - s * 0.38)
          ..lineTo(c.dx + s * 0.13, c.dy - s * 0.28)
          ..lineTo(c.dx + s * 0.4, c.dy - s * 0.38)
          ..lineTo(c.dx + s * 0.4, c.dy + s * 0.28)
          ..lineTo(c.dx + s * 0.13, c.dy + s * 0.38)
          ..lineTo(c.dx - s * 0.13, c.dy + s * 0.28)
          ..lineTo(c.dx - s * 0.4, c.dy + s * 0.38)
          ..close();
        canvas.drawPath(outline, stroke..strokeWidth = s * 0.06);
        canvas.drawLine(Offset(c.dx - s * 0.13, c.dy - s * 0.38),
            Offset(c.dx - s * 0.13, c.dy + s * 0.28), stroke);
        canvas.drawLine(Offset(c.dx + s * 0.13, c.dy - s * 0.28),
            Offset(c.dx + s * 0.13, c.dy + s * 0.38), stroke);
        final route = Path()
          ..moveTo(c.dx - s * 0.27, c.dy + s * 0.18)
          ..quadraticBezierTo(
              c.dx, c.dy - s * 0.25, c.dx + s * 0.27, c.dy - s * 0.12);
        canvas.drawPath(route, stroke..strokeWidth = s * 0.07);
        canvas.drawCircle(
            Offset(c.dx - s * 0.27, c.dy + s * 0.18), s * 0.08, fill);
        canvas.drawCircle(
            Offset(c.dx + s * 0.27, c.dy - s * 0.12), s * 0.08, fill);
      case FinderMode.radar:
        canvas.drawCircle(c, s * 0.38, stroke);
        canvas.drawCircle(c, s * 0.16, stroke..strokeWidth = s * 0.05);
        canvas.drawLine(
            c, c + Offset(s * 0.27, -s * 0.27), stroke..strokeWidth = s * 0.08);
        canvas.drawCircle(c + Offset(-s * 0.18, s * 0.2), s * 0.07, fill);
      case FinderMode.find:
        // Arrow inside proximity rings.
        canvas.drawCircle(c, s * 0.42, stroke..strokeWidth = s * 0.05);
        canvas.drawCircle(c, s * 0.3, stroke..strokeWidth = s * 0.07);
        final arrow = Path()
          ..moveTo(c.dx, c.dy - s * 0.2)
          ..lineTo(c.dx + s * 0.13, c.dy + s * 0.15)
          ..lineTo(c.dx, c.dy + s * 0.07)
          ..lineTo(c.dx - s * 0.13, c.dy + s * 0.15)
          ..close();
        canvas.drawPath(arrow, fill);
    }
  }

  @override
  bool shouldRepaint(covariant NavIconPainter oldDelegate) =>
      oldDelegate.mode != mode ||
      oldDelegate.color != color ||
      oldDelegate.accent != accent;
}
