// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/services/geo.dart';
import 'package:party_find_me/services/route_math.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';

import 'test_helpers.dart';

void main() {
  test('eta at crowd walking speed', () {
    expect(RouteMath.etaSeconds(0), 0);
    expect(RouteMath.etaSeconds(110), closeTo(100, 1e-9));
    expect(RouteMath.formatEta(0), 'Here');
    expect(RouteMath.formatEta(30), 'Under 1 min');
    expect(RouteMath.formatEta(150), '3 min');
  });

  test('progress and segments', () {
    expect(RouteMath.progress(start: 40, current: 40), 0);
    expect(RouteMath.progress(start: 40, current: 10), 0.75);
    expect(RouteMath.progress(start: 40, current: 60), 0); // friend moved away
    expect(RouteMath.progress(start: 0, current: 0), 1);
    expect(RouteMath.filledSegments(0.75), 6);
    expect(RouteMath.filledSegments(1), 8);
  });

  testWidgets('walking updates distance, ETA, progress and the route line',
      (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app);
    await openTab(tester, 'map');
    // 12 m apart along the hallway.
    await placeOnHallway(tester, app, friendId: 'f0', friendX: 12, userX: 0);
    final friend = state.selectedFriend!;

    String text(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

    expect(text('routeTitle'), 'Route to ${friend.name}');
    expect(text('routeDistance'), '12 m');
    expect(text('routeProgress'), '0%');
    expect(text('routeEta'), 'Under 1 min');
    // One solid line from you to the friend, on the same map as the venue.
    final layer = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
    expect(layer.polylines, hasLength(1));
    expect(layer.polylines.single.points.last.latitude,
        closeTo(friend.position.lat, 1e-9));
    expect(find.byKey(Key('mapFriend-${friend.id}')), findsOneWidget);

    await scrollToInTab(
        tester, 'map', find.byKey(const Key('routeWalkButton')));
    await tester.tap(find.byKey(const Key('routeWalkButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routeWalkButton')));
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(find
        .descendant(
            of: find.byKey(const Key('screen-map')),
            matching: find.byType(Scrollable))
        .first);
    scrollable.position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(text('routeDistance'), '6 m');
    expect(text('routeProgress'), '50%');
    expect(find.byKey(const Key('routeSegment-3-on')), findsOneWidget);
    expect(find.byKey(const Key('routeSegment-4-off')), findsOneWidget);
  });

  testWidgets('the route follows the meeting point when it is the target',
      (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app);
    await state.setMeetingAtPoi(state.venue!.poiById('bar')!);
    state.targetMeetingPoint();
    await openTab(tester, 'map');

    expect(find.text('Route to the meeting point'), findsOneWidget);
    final layer = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
    // Just the route; no separate dashed line when you're already going there.
    expect(layer.polylines, hasLength(1));
    expect(layer.polylines.single.points.last.latitude,
        closeTo(state.meetingPoint!.position.lat, 1e-9));
  });

  testWidgets('routes follow the walkways and come with directions',
      (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app);
    await openTab(tester, 'map');
    const venue = SimulatedFriendRepository.venue;
    // Friend at the main stage, you in the hallway west of the dance floor.
    app.repo.moveFriendTo(
        'PARTY1', 'f0', Geo.offset(venue.origin, north: 20, east: 0),
        floor: 0);
    await tester.pump();
    state.setUserPosition(Geo.offset(venue.origin, north: -22, east: -15),
        floor: 0);
    state.selectFriend('f0');
    await tester.pumpAndSettle();

    // A real route: around the corner, not a straight line.
    final line =
        tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines;
    expect(line, hasLength(1));
    expect(line.single.points.length, greaterThan(2));
    expect(tester.widget<Text>(find.byKey(const Key('routeDistance'))).data,
        '57 m');
    expect(tester.widget<Text>(find.byKey(const Key('nextStep'))).data,
        'Head east, then: Turn left at Dance floor entrance in 15 m');

    await scrollToInTab(tester, 'map', find.byKey(const Key('directions')));
    final name = state.selectedFriend!.name;
    expect(find.text('Head east'), findsOneWidget);
    expect(find.text('Turn left at Dance floor entrance'), findsOneWidget);
    expect(find.text('Arrive at $name'), findsOneWidget);
    expect(find.text('Directions · 57 m walk'), findsOneWidget);
  });

  testWidgets('walking a route upstairs takes you to the next floor',
      (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app);
    await openTab(tester, 'map');
    const venue = SimulatedFriendRepository.venue;
    // Friend at the lounge upstairs; you near the stairs at the bottom.
    app.repo.moveFriendTo(
        'PARTY1', 'f1', Geo.offset(venue.origin, north: 22, east: -32),
        floor: 1);
    await tester.pump();
    state.setUserPosition(Geo.offset(venue.origin, north: 30, east: -45),
        floor: 0);
    state.selectFriend('f1');
    await tester.pumpAndSettle();

    expect(state.route!.usesStairs, isTrue);
    expect(find.byKey(const Key('mapStairs')), findsOneWidget);
    expect(find.textContaining('Your route continues on Mezzanine.'),
        findsOneWidget);
    // Looking at the floor above: the route doesn't "continue" on the
    // floor you're standing on.
    await tester.tap(find.byKey(const Key('floor-1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('You are on Ground.'), findsOneWidget);
    expect(find.textContaining('continues on Ground'), findsNothing);
    await tester.tap(find.byKey(const Key('floor-0')));
    await tester.pumpAndSettle();
    // In the next-turn line at the top and in the directions list.
    expect(tester.widget<Text>(find.byKey(const Key('nextStep'))).data,
        contains('Take the stairs up to Mezzanine'));
    expect(
        find.textContaining('Take the stairs up to Mezzanine'), findsWidgets);

    // 8 m to the stairs, 15 m of stairs.
    state.walkTowardTarget(24);
    await tester.pumpAndSettle();
    expect(state.userFloor, 1);

    // The Find tab knew they were on another floor until now.
    await openTab(tester, 'find');
    expect(find.byKey(const Key('floorWarning')), findsNothing);
  });

  testWidgets('a friend outside is reached through the entrance',
      (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app);
    await openTab(tester, 'map');
    const venue = SimulatedFriendRepository.venue;
    app.repo.moveFriendTo(
        'PARTY1', 'f0', Geo.offset(venue.origin, north: -60, east: -72),
        floor: 0);
    await tester.pump();
    state.selectFriend('f0');
    await tester.pumpAndSettle();
    await clearSnackBars(tester);

    final lines =
        tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines;
    // Indoors to the door, then a dashed leg outside.
    expect(lines, hasLength(2));
    expect(lines.last.pattern, isNot(const StrokePattern.solid()));
    expect(state.route!.goesOutside, isTrue);
    await scrollToInTab(tester, 'map', find.byKey(const Key('directions')));
    expect(find.textContaining('Leave by the Entrance'), findsOneWidget);
  });
}
