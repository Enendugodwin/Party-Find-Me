import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/painters/direction_painter.dart';
import 'package:party_find_me/painters/nav_icon_painter.dart';
import 'package:party_find_me/painters/proximity_painter.dart';
import 'package:party_find_me/screens/find_screen.dart';
import 'package:party_find_me/services/proximity.dart';

import 'test_helpers.dart';

void main() {
  test('arrow angle is bearing minus heading, short way round', () {
    expect(FindScreen.arrowAngleDeg(90, 0), 90);
    expect(FindScreen.arrowAngleDeg(90, 90), 0);
    expect(FindScreen.arrowAngleDeg(10, 350), 20);
    expect(FindScreen.arrowAngleDeg(350, 10), -20);
  });

  test('turn hints', () {
    expect(FindScreen.turnHint(5), 'Straight ahead');
    expect(FindScreen.turnHint(-40), 'Turn left 40°');
    expect(FindScreen.turnHint(70), 'Turn right 70°');
    expect(FindScreen.turnHint(-175), 'Turn around');
  });

  test('signal strength and bars', () {
    expect(Proximity.signalStrength(0.5), 1);
    expect(Proximity.signalStrength(60), 0);
    expect(Proximity.signalStrength(100), 0);
    expect(
        Proximity.signalStrength(5), greaterThan(Proximity.signalStrength(20)));
    expect(Proximity.filledBars(1), 5);
    expect(Proximity.filledBars(0), 0);
    expect(Proximity.filledBars(0.41), 3);
  });

  test('tracker thresholds', () {
    final t = ProximityTracker();
    expect(t.update(20), ProximityHint.steady); // first reading
    expect(t.update(19.8), ProximityHint.steady); // under 0.5 m change
    expect(t.update(18), ProximityHint.warmer);
    expect(t.update(18.2), ProximityHint.warmer); // sticky
    expect(t.update(19), ProximityHint.colder);
    expect(t.update(5.0), ProximityHint.warmer); // exactly 5 m is not found
    expect(t.update(4.9), ProximityHint.found);
    expect(t.update(8), ProximityHint.steady); // lost them, start over
  });

  test('there are three modes: Map, Radar and Find', () {
    expect(FinderMode.values.map((m) => m.label), ['Map', 'Radar', 'Find']);
  });

  testWidgets(
      'one screen: arrow follows the heading, rings and hint follow '
      'distance, then found', (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app);
    // Friend due east, 12 m away along the hallway.
    await placeOnHallway(tester, app, friendId: 'f0', friendX: 12, userX: 0);
    final friend = state.selectedFriend!;
    await openTab(tester, 'find');
    expect(find.byKey(const Key('screen-find')), findsOneWidget);

    double arrowDeg() {
      final paint =
          tester.widget<CustomPaint>(find.byKey(const Key('directionArrow')));
      return (paint.painter! as DirectionPainter).angleRad * 180 / math.pi;
    }

    double rings() => (tester
            .widget<CustomPaint>(find.byKey(const Key('proximityRings')))
            .painter! as ProximityPainter)
        .strength;

    String text(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

    // Direction part.
    expect(arrowDeg(), closeTo(90, 0.5));
    expect(text('turnHint'), 'Turn right 90°');
    app.heading.setHeading(90);
    await tester.pumpAndSettle();
    expect(arrowDeg(), closeTo(0, 0.5));
    expect(text('turnHint'), 'Straight ahead');

    // Proximity part, on the same screen.
    expect(text('findDistance'), '12 m');
    expect(text('proximityHint'), 'Keep looking');
    final farStrength = rings();

    await tester.tap(find.byKey(const Key('walkButton'))); // 9 m
    await tester.pumpAndSettle();
    expect(text('findDistance'), '9 m');
    expect(text('proximityHint'), 'Warmer');
    expect(rings(), greaterThan(farStrength));
    expect(arrowDeg(), closeTo(0, 0.5)); // still pointing at them

    await tester.tap(find.byKey(const Key('walkButton'))); // 6 m
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('proximityFound')), findsNothing);

    await tester.tap(find.byKey(const Key('walkButton'))); // 3 m
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('proximityFound')), findsOneWidget);
    expect(find.text('You found ${friend.name}! Look around you.'),
        findsOneWidget);
    // The arrow gives way to a check mark, and walking stops.
    expect(find.byKey(const Key('directionArrow')), findsNothing);
    expect(find.byKey(const Key('foundIcon')), findsOneWidget);
    final walk =
        tester.widget<FilledButton>(find.byKey(const Key('walkButton')));
    expect(walk.onPressed, isNull);
  });
}
