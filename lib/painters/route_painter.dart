// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Draws a schematic route from the start dot to the end dot.
///
/// When [progress] (0..1) is given, a marker is drawn that far along the path.
class RoutePainter extends CustomPainter {
  const RoutePainter({this.progress});

  final double? progress;

  Path buildPath(Size size) {
    return Path()
      ..moveTo(size.width * 0.17, size.height * 0.72)
      ..cubicTo(
        size.width * 0.16,
        size.height * 0.48,
        size.width * 0.43,
        size.height * 0.63,
        size.width * 0.57,
        size.height * 0.43,
      )
      ..cubicTo(
        size.width * 0.83,
        size.height * 0.19,
        size.width * 0.30,
        size.height * 0.22,
        size.width * 0.80,
        size.height * 0.12,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = buildPath(size);

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    _dot(canvas, Offset(size.width * 0.17, size.height * 0.72),
        AppColors.sageDark, 7);
    _dot(canvas, Offset(size.width * 0.80, size.height * 0.12), AppColors.sage,
        7);

    final p = progress;
    if (p != null) {
      final metric = path.computeMetrics().first;
      final tangent =
          metric.getTangentForOffset(metric.length * p.clamp(0.0, 1.0));
      if (tangent != null) {
        _dot(canvas, tangent.position, AppColors.navy, 9);
      }
    }
  }

  void _dot(Canvas canvas, Offset position, Color color, double radius) {
    canvas.drawCircle(position, radius, Paint()..color = AppColors.outline);
    canvas.drawCircle(position, radius - 2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant RoutePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
