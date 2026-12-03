// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Isometric venue illustration used by the design gallery card.
class VenuePainter extends CustomPainter {
  const VenuePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    final large = Path()
      ..moveTo(0, size.height * 0.45)
      ..lineTo(size.width, size.height * 0.13)
      ..lineTo(size.width, size.height * 0.48)
      ..lineTo(0, size.height * 0.79)
      ..close();

    paint.color = AppColors.sage;
    canvas.drawPath(large, paint);
    canvas.drawPath(
      large,
      Paint()
        ..color = AppColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final platform = Path()
      ..moveTo(0, size.height * 0.45)
      ..lineTo(size.width * 0.45, size.height * 0.45)
      ..lineTo(size.width * 0.45, size.height * 0.65)
      ..lineTo(0, size.height * 0.79)
      ..close();
    paint.color = AppColors.sage;
    canvas.drawPath(platform, paint);

    final top = Path()
      ..moveTo(0, size.height * 0.45)
      ..lineTo(size.width * 0.45, size.height * 0.45)
      ..lineTo(size.width * 0.30, size.height * 0.38)
      ..lineTo(0, size.height * 0.38)
      ..close();
    paint.color = AppColors.beige;
    canvas.drawPath(top, paint);

    final middle = Path()
      ..moveTo(size.width * 0.45, size.height * 0.45)
      ..lineTo(size.width * 0.45, size.height * 0.65)
      ..lineTo(size.width * 0.62, size.height * 0.70)
      ..lineTo(size.width * 0.62, size.height * 0.51)
      ..close();
    paint.color = AppColors.navy;
    canvas.drawPath(middle, paint);
    canvas.drawPath(
      middle,
      Paint()
        ..color = AppColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    canvas.drawLine(
      Offset(0, size.height * 0.79),
      Offset(size.width, size.height * 0.48),
      Paint()
        ..color = AppColors.outline
        ..strokeWidth = 1.3,
    );
  }

  @override
  bool shouldRepaint(covariant VenuePainter oldDelegate) => false;
}
