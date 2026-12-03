// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/services/geo.dart';
import 'package:party_find_me/services/map_geometry.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';

import 'test_helpers.dart';

void main() {
  test('venue bounds and points line up with the venue size', () {
    const venue = SimulatedFriendRepository.venue;
    final b = MapGeometry.venueBounds(venue);
    final c = MapGeometry.venuePoint(venue, 0, 0);
    expect(c.latitude, closeTo(venue.origin.lat, 1e-12));
    expect(b.contains(MapGeometry.venuePoint(venue, 59, 44)), isTrue);
    expect(b.contains(MapGeometry.venuePoint(venue, 61, 0)), isFalse);
    expect(MapGeometry.venueOutline(venue), hasLength(4));
  });

  testWidgets('map shows the right friends per floor', (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app, friendId: 'f0');
    await openTab(tester, 'map');
    expect(find.byKey(const Key('venueMap')), findsOneWidget);
    expect(find.byType(FlutterMap), findsOneWidget);

    final ground = state.friends.where((f) => f.floor == 0).toList();
    final upstairs = state.friends.where((f) => f.floor == 1).toList();
    expect(upstairs, isNotEmpty);

    // f0 is on the ground floor, so the map opens there with you visible.
    for (final f in ground) {
      expect(find.byKey(Key('mapFriend-${f.id}')), findsOneWidget);
    }
    for (final f in upstairs) {
      expect(find.byKey(Key('mapFriend-${f.id}')), findsNothing);
    }
    expect(find.byKey(const Key('mapUser')), findsOneWidget);
    expect(find.byKey(const Key('mapPoi-bar')), findsOneWidget);

    await tester.tap(find.byKey(const Key('floor-1')));
    await tester.pumpAndSettle();
    for (final f in upstairs) {
      expect(find.byKey(Key('mapFriend-${f.id}')), findsOneWidget);
    }
    for (final f in ground) {
      expect(find.byKey(Key('mapFriend-${f.id}')), findsNothing);
    }
    expect(find.byKey(const Key('mapUser')), findsNothing);
    expect(find.byKey(const Key('mapPoi-lounge')), findsOneWidget);
    expect(find.textContaining('You are on Ground.'), findsOneWidget);
    expect(find.textContaining('is on Ground.'), findsOneWidget);
  });

  testWidgets('tapping a friend pin on the map targets them', (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app, friendId: 'f0');
    await openTab(tester, 'map');
    final me = state.userPosition;

    final other = state.friends.firstWhere((f) => f.floor == 0 && f.id != 'f0');
    await tester.tap(find.byKey(Key('mapFriend-${other.id}')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(state.selectedFriendId, other.id);
    expect(find.text('Finding ${other.name}'), findsOneWidget);
    // A pin tap must not also count as "move me here".
    expect(state.userPosition, me);
  });

  testWidgets('tapping empty map moves you, but only on your floor',
      (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app, friendId: 'f0');
    await openTab(tester, 'map');
    const venue = SimulatedFriendRepository.venue;

    Future<void> tapVenuePoint(double x, double y) async {
      final camera =
          MapCamera.of(tester.element(find.byKey(const Key('mapPoi-bar'))));
      final offset =
          camera.latLngToScreenOffset(MapGeometry.venuePoint(venue, x, y));
      await tester.tapAt(tester.getTopLeft(find.byType(FlutterMap)) + offset);
      // Let the double-tap-zoom recognizer give up so the single tap fires.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
    }

    // Friends spawn within 80% of the venue, so this corner is empty.
    await tapVenuePoint(-55, 42);
    final local = Geo.toLocal(venue.origin, state.userPosition);
    expect(local.east, closeTo(-55, 1.5));
    expect(local.north, closeTo(42, 1.5));

    final before = state.userPosition;
    await tester.tap(find.byKey(const Key('floor-1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Switch to Ground'), findsOneWidget);
    final camera =
        MapCamera.of(tester.element(find.byKey(const Key('mapPoi-lounge'))));
    final offset =
        camera.latLngToScreenOffset(MapGeometry.venuePoint(venue, 50, -40));
    await tester.tapAt(tester.getTopLeft(find.byType(FlutterMap)) + offset);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(state.userPosition, before);
  });

  testWidgets('zoom buttons and recenter move the camera', (tester) async {
    final app = TestApp();
    await openShell(tester, app);
    await openTab(tester, 'map');

    double zoom() =>
        MapCamera.of(tester.element(find.byKey(const Key('mapZoomIn')))).zoom;
    final start = zoom();

    await tester.tap(find.byKey(const Key('mapZoomIn')));
    await tester.pumpAndSettle();
    expect(zoom(), closeTo(start + 1, 1e-9));

    await tester.tap(find.byKey(const Key('mapZoomOut')));
    await tester.tap(find.byKey(const Key('mapZoomOut')));
    await tester.pumpAndSettle();
    expect(zoom(), closeTo(start - 1, 1e-9));

    await tester.tap(find.byKey(const Key('mapRecenter')));
    await tester.pumpAndSettle();
    expect(zoom(), closeTo(start, 1e-9));
  });

  testWidgets('places set and clear the meeting point from list or map',
      (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app);
    await openTab(tester, 'map');
    expect(find.byKey(const Key('mapMeeting')), findsNothing);

    await scrollToInTab(tester, 'map', find.byKey(const Key('poi-bar')));
    await tester.tap(find.byKey(const Key('poi-bar')));
    await tester.pumpAndSettle();
    expect(state.meetingPoint?.poiId, 'bar');
    expect(state.meetingPoint?.label, 'Main bar');
    expect(state.meetingPoint?.setBy, 'Ana');
    expect(find.text('Meeting point'), findsOneWidget);
    await scrollTabToTop(tester, 'map');
    // Only your route is drawn; the meeting point is shown by its flag.
    expect(tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines,
        hasLength(1));
    expect(find.byKey(const Key('mapMeeting')), findsOneWidget);
    // The flag takes the place of the bar's own pin.
    expect(find.byKey(const Key('mapPoi-bar')), findsNothing);

    await scrollToInTab(tester, 'map', find.byKey(const Key('poi-bar')));
    await tester.tap(find.byKey(const Key('poi-bar')));
    await tester.pumpAndSettle();
    expect(state.meetingPoint, isNull);
    await scrollTabToTop(tester, 'map');
    expect(tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines,
        hasLength(1));
    expect(find.byKey(const Key('mapPoi-bar')), findsOneWidget);
  });

  testWidgets('drop meeting point, then tap the map to place it',
      (tester) async {
    final app = TestApp();
    final state = await openShell(tester, app);
    await openTab(tester, 'map');
    const venue = SimulatedFriendRepository.venue;
    final me = state.userPosition;

    await tester.tap(find.byKey(const Key('dropMeetingButton')));
    await tester.pumpAndSettle();
    expect(
        find.text('Tap the map where everyone should meet.'), findsOneWidget);

    final camera =
        MapCamera.of(tester.element(find.byKey(const Key('mapZoomIn'))));
    // Inside the dance floor zone, away from every pin.
    final offset =
        camera.latLngToScreenOffset(MapGeometry.venuePoint(venue, -20, 0));
    await tester.tapAt(tester.getTopLeft(find.byType(FlutterMap)) + offset);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    final m = state.meetingPoint!;
    expect(m.label, 'Dance floor');
    expect(m.floor, 0);
    final local = Geo.toLocal(venue.origin, m.position);
    expect(local.east, closeTo(-20, 1.5));
    expect(local.north, closeTo(0, 1.5));
    // Placing a pin does not move you.
    expect(state.userPosition, me);
    expect(find.text('Drop pin'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mapMeeting')));
    await tester.pumpAndSettle();
    expect(state.targetIsMeetingPoint, isTrue);
    expect(find.text('Going to the meeting point'), findsOneWidget);

    await tester.tap(find.byKey(const Key('clearMeetingButton')));
    await tester.pumpAndSettle();
    expect(state.meetingPoint, isNull);
    expect(state.target, isNull);
  });
}
