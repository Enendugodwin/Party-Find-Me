import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Concentric rings. Inner rings fill in as the signal gets stronger.
class ProximityPainter extends CustomPainter {
  const ProximityPainter({required this.strength, required this.found});

  final double strength;
  final bool found;

  static const rings = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2 - 4;
    // Number of rings lit, counted from the outside in.
    final lit = (strength.clamp(0.0, 1.0) * rings).ceil();

    for (var i = rings; i >= 1; i--) {
      final r = maxR * i / rings;
      final isLit = rings - i < lit;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = isLit
              ? (found ? AppColors.sage : AppColors.beige)
                  .withValues(alpha: 0.25 + 0.15 * (rings - i))
              : AppColors.card,
      );
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = AppColors.outline.withValues(alpha: isLit ? 0.9 : 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    canvas.drawCircle(c, 10, Paint()..color = AppColors.outline);
    canvas.drawCircle(
        c, 8, Paint()..color = found ? AppColors.sageDark : AppColors.navy);
  }

  @override
  bool shouldRepaint(covariant ProximityPainter oldDelegate) =>
      oldDelegate.strength != strength || oldDelegate.found != found;
}
