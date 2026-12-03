import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A circle with an arrow. [angleRad] rotates the arrow clockwise from "up".
class DirectionPainter extends CustomPainter {
  const DirectionPainter(this.color, {this.angleRad = 0});

  final Color color;
  final double angleRad;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.48;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final arrow = Path()
      ..moveTo(center.dx, center.dy - radius * 0.58)
      ..lineTo(center.dx + radius * 0.37, center.dy + radius * 0.48)
      ..lineTo(center.dx, center.dy + radius * 0.25)
      ..lineTo(center.dx - radius * 0.37, center.dy + radius * 0.48)
      ..close();

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angleRad);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawPath(
      arrow,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      arrow,
      Paint()
        ..color = AppColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DirectionPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.angleRad != angleRad;
  }
}
