// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/painters/radar_painter.dart';
import 'package:party_find_me/screens/radar_screen.dart';

import 'test_helpers.dart';

void main() {
  const size = Size(200, 200);
  final usable = RadarPainter.radiusFor(size) * 0.9;

  Offset pos(double bearing, double heading, [double distance = 100]) =>
      RadarPainter.blipPosition(size,
          bearingDeg: bearing,
          distance: distance,
          headingDeg: heading,
          maxRange: 100);

  test('blip positions follow bearing, heading-up', () {
    // Facing north: east friend is to the right.
    expect(pos(90, 0).dx, closeTo(100 + usable, 1e-6));
    expect(pos(90, 0).dy, closeTo(100, 1e-6));
    // Facing east: the same friend is straight ahead (top).
    expect(pos(90, 90).dx, closeTo(100, 1e-6));
    expect(pos(90, 90).dy, closeTo(100 - usable, 1e-6));
    // Behind you is at the bottom; half range is half way out.
    expect(pos(180, 0, 50).dy, closeTo(100 + usable / 2, 1e-6));
    // Beyond range clamps to the edge.
    expect(pos(0, 0, 500).dy, closeTo(100 - usable, 1e-6));
  });

  test('range rounds up to 25 m steps', () {
    expect(RadarScreen.rangeFor([]), 25);
    expect(RadarScreen.rangeFor([3, 26]), 50);
    expect(RadarScreen.rangeFor([75]), 75);
  });

  testWidgets('tapping a dot selects that friend', (tester) async {
    final state = await openShell(tester, TestApp());
    expect(find.byKey(const Key('screen-radar')), findsOneWidget);
    expect(state.selectedFriendId, 'f0');

    final canvas = find.byKey(const Key('radarCanvas'));
    final rect = tester.getRect(canvas);
    final blips = RadarScreen.blipsFor(state);
    final range = RadarScreen.rangeFor(blips.map((b) => b.distance));
    final target = blips.firstWhere((b) => b.id != 'f0');
    final p = RadarPainter.blipPosition(rect.size,
        bearingDeg: target.bearingDeg,
        distance: target.distance,
        headingDeg: state.heading,
        maxRange: range);

    // Make sure no other dot is closer to the tap point.
    expect(
        RadarScreen.hitTest(rect.size, p, blips,
            headingDeg: state.heading, maxRange: range),
        target.id);

    await tester.tapAt(rect.topLeft + p);
    await tester.pumpAndSettle();
    expect(state.selectedFriendId, target.id);
    final name = state.friendById(target.id)!.name;
    expect(find.text('Finding $name'), findsOneWidget);
  });
}
