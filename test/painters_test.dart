import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/painters/direction_painter.dart';
import 'package:party_find_me/painters/radar_painter.dart';
import 'package:party_find_me/painters/route_painter.dart';
import 'package:party_find_me/painters/venue_painter.dart';
import 'package:party_find_me/theme/app_colors.dart';

void main() {
  void paintOnce(dynamic painter) {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    painter.paint(canvas, const Size(200, 200));
    recorder.endRecording();
  }

  test('painters construct and paint with defaults and with data', () {
    paintOnce(const RoutePainter());
    paintOnce(const RoutePainter(progress: 0.5));
    paintOnce(const RadarPainter());
    paintOnce(const RadarPainter(blips: [
      RadarBlip(id: 'a', bearingDeg: 90, distance: 40, color: AppColors.sage),
    ], headingDeg: 30, selectedId: 'a'));
    paintOnce(const VenuePainter());
    paintOnce(const DirectionPainter(AppColors.beige, angleRad: 1.2));
  });

  test('repaint flags react to data changes', () {
    expect(
      const DirectionPainter(AppColors.sage, angleRad: 1)
          .shouldRepaint(const DirectionPainter(AppColors.sage)),
      isTrue,
    );
    expect(
      const RoutePainter(progress: 0.2)
          .shouldRepaint(const RoutePainter(progress: 0.2)),
      isFalse,
    );
  });
}
