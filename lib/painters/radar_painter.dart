import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/foundation.dart' show listEquals;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A friend (or the meeting point) shown on the radar.
class RadarBlip {
  const RadarBlip({
    required this.id,
    required this.bearingDeg,
    required this.distance,
    required this.color,
    this.square = false,
  });

  final String id;

  /// Absolute bearing from the user to the friend, degrees clockwise from north.
  final double bearingDeg;

  /// Distance in meters.
  final double distance;
  final Color color;

  /// Drawn as a square instead of a dot. Used for the meeting point.
  final bool square;

  @override
  bool operator ==(Object other) =>
      other is RadarBlip &&
      other.id == id &&
      other.bearingDeg == bearingDeg &&
      other.distance == distance &&
      other.color == color &&
      other.square == square;

  @override
  int get hashCode => Object.hash(id, bearingDeg, distance, color, square);
}

/// Draws the radar. With [blips] == null it draws the static demo used by the
/// design gallery. Otherwise it draws a heading-up radar: the top of the radar
/// is the direction the user is facing.
class RadarPainter extends CustomPainter {
  const RadarPainter({
    this.blips,
    this.headingDeg = 0,
    this.maxRange = 100,
    this.selectedId,
  });

  final List<RadarBlip>? blips;
  final double headingDeg;
  final double maxRange;
  final String? selectedId;

  static double radiusFor(Size size) =>
      math.min(size.width, size.height) * 0.43;

  /// Where a friend is drawn. Heading-up: relative angle = bearing - heading.
  static Offset blipPosition(
    Size size, {
    required double bearingDeg,
    required double distance,
    required double headingDeg,
    required double maxRange,
  }) {
    final center = Offset(size.width / 2, size.height / 2);
    final usable = radiusFor(size) * 0.9;
    final frac = (distance / maxRange).clamp(0.0, 1.0);
    final rel = (bearingDeg - headingDeg) * math.pi / 180;
    return Offset(
      center.dx + usable * frac * math.sin(rel),
      center.dy - usable * frac * math.cos(rel),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = radiusFor(size);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.sage
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.drawCircle(
      center,
      radius - 5,
      Paint()
        ..color = AppColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final list = blips;
    if (list == null) {
      _paintDemo(canvas, center, radius);
      return;
    }

    // Half-range guide ring.
    canvas.drawCircle(
      center,
      radius * 0.45,
      Paint()
        ..color = AppColors.grey
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    _paintNorth(canvas, center, radius);
    _paintUser(canvas, center);

    for (final blip in list) {
      final pos = blipPosition(
        size,
        bearingDeg: blip.bearingDeg,
        distance: blip.distance,
        headingDeg: headingDeg,
        maxRange: maxRange,
      );
      if (blip.id == selectedId) {
        canvas.drawCircle(
          pos,
          12,
          Paint()
            ..color = AppColors.outline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      if (blip.square) {
        final r = Rect.fromCenter(center: pos, width: 14, height: 14);
        canvas.drawRect(r, Paint()..color = blip.color);
        canvas.drawRect(
            r,
            Paint()
              ..color = AppColors.outline
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5);
        continue;
      }
      canvas.drawCircle(pos, 7, Paint()..color = AppColors.outline);
      canvas.drawCircle(pos, 5.5, Paint()..color = blip.color);
    }
  }

  void _paintNorth(Canvas canvas, Offset center, double radius) {
    final rel = -headingDeg * math.pi / 180;
    final pos = Offset(
      center.dx + (radius - 2.5) * math.sin(rel),
      center.dy - (radius - 2.5) * math.cos(rel),
    );
    canvas.drawCircle(pos, 10, Paint()..color = AppColors.card);
    canvas.drawCircle(
      pos,
      10,
      Paint()
        ..color = AppColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final tp = TextPainter(
      text: const TextSpan(
        text: 'N',
        style: TextStyle(
          color: AppColors.outline,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
  }

  void _paintUser(Canvas canvas, Offset center) {
    final pointer = Path()
      ..moveTo(center.dx, center.dy - 12)
      ..lineTo(center.dx + 8, center.dy + 9)
      ..lineTo(center.dx, center.dy + 4)
      ..lineTo(center.dx - 8, center.dy + 9)
      ..close();
    canvas.drawPath(pointer, Paint()..color = AppColors.sageDark);
    canvas.drawPath(
      pointer,
      Paint()
        ..color = AppColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _paintDemo(Canvas canvas, Offset center, double radius) {
    final arrow = Path()
      ..moveTo(center.dx, center.dy - radius * 0.65)
      ..lineTo(center.dx - 8, center.dy - radius * 0.35)
      ..lineTo(center.dx + 8, center.dy - radius * 0.35)
      ..close();
    canvas.drawPath(arrow, Paint()..color = AppColors.navy);

    final pointer = Path()
      ..moveTo(center.dx - 3, center.dy + 8)
      ..lineTo(center.dx + 19, center.dy - 14)
      ..lineTo(center.dx + 10, center.dy + 13)
      ..close();
    canvas.drawPath(pointer, Paint()..color = AppColors.sageDark);

    _dot(canvas, center.translate(-radius * 0.55, 0), AppColors.sage);
    _dot(canvas, center.translate(radius * 0.55, -radius * 0.55),
        AppColors.beige);
    _dot(canvas, center.translate(-radius * 0.2, radius * 0.65),
        AppColors.beige);
  }

  void _dot(Canvas canvas, Offset position, Color color) {
    canvas.drawCircle(position, 5, Paint()..color = AppColors.outline);
    canvas.drawCircle(position, 3.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant RadarPainter oldDelegate) =>
      oldDelegate.headingDeg != headingDeg ||
      oldDelegate.maxRange != maxRange ||
      oldDelegate.selectedId != selectedId ||
      !listEquals(oldDelegate.blips, blips);
}
