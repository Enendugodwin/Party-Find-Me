// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/main.dart';
import 'package:party_find_me/services/geo.dart';
import 'package:party_find_me/services/heading_source.dart';
import 'package:party_find_me/services/session_store.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';
import 'package:party_find_me/state/app_scope.dart';
import 'package:party_find_me/state/app_state.dart';

/// A deterministic app: no timers, no latency, nobody wanders off.
class TestApp {
  TestApp(
      {SavedSession? saved,
      Uri? uri,
      this.screen = const Size(430, 932),
      this.pixelRatio = 1.0})
      : repo = SimulatedFriendRepository(
          seed: 11,
          autoTick: false,
          latency: Duration.zero,
          replyDelay: const Duration(seconds: 1),
          leaveChance: 0,
        ),
        heading = SimulatedHeadingSource(),
        store = MemorySessionStore(saved),
        uri = uri ?? Uri.parse('http://localhost:5055/');

  final SimulatedFriendRepository repo;
  final SimulatedHeadingSource heading;
  final MemorySessionStore store;
  final Uri uri;

  /// Physical screen size and density, e.g. a Pixel 2 is 1080x1920 at 2.625.
  final Size screen;
  final double pixelRatio;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = pixelRatio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PartyFindMeApp(
        repository: repo,
        headingSource: heading,
        sessionStore: store,
        initialUri: uri,
        showMapTiles: false,
      ),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> signIn(WidgetTester tester, [String name = 'Ana']) async {
  await tester.enterText(find.byKey(const Key('nameField')), name);
  await tester.tap(find.byKey(const Key('continueButton')));
  await tester.pumpAndSettle();
}

Future<void> joinDemoGroup(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('codeField')), 'party1');
  await tester.tap(find.byKey(const Key('joinGroupButton')));
  await tester.pumpAndSettle();
}

/// The live app state (AppScope sits above MaterialApp).
AppState stateOf(WidgetTester tester) =>
    AppScope.read(tester.element(find.byType(MaterialApp)));

/// Puts [friendId] and you on the main ground-floor hallway (y = -22 m), so
/// walking routes are straight and distances easy to check. Restarts the
/// route to that friend.
Future<void> placeOnHallway(
  WidgetTester tester,
  TestApp app, {
  required String friendId,
  required double friendX,
  required double userX,
}) async {
  const venue = SimulatedFriendRepository.venue;
  final state = stateOf(tester);
  app.repo.moveFriendTo(state.group!.code, friendId,
      Geo.offset(venue.origin, north: -22, east: friendX),
      floor: 0);
  await tester.pump();
  state.setUserPosition(Geo.offset(venue.origin, north: -22, east: userX),
      floor: 0);
  state.selectFriend(friendId);
  await tester.pumpAndSettle();
}

/// Signs in, joins PARTY1, targets [friendId] and opens the shell.
Future<AppState> openShell(WidgetTester tester, TestApp app,
    {String friendId = 'f0'}) async {
  await app.pump(tester);
  await signIn(tester);
  await joinDemoGroup(tester);
  await tester.tap(find.byKey(Key('friend-$friendId')));
  await tester.pumpAndSettle();
  return stateOf(tester);
}

Future<void> openTab(WidgetTester tester, String mode) async {
  await tester.tap(find.byKey(Key('tab-$mode')));
  await tester.pumpAndSettle();
}

/// Scrolls the current finder tab to the bottom so [target] gets built, then
/// brings it on screen. Dragging would pan the map instead of the page.
Future<void> scrollToInTab(
    WidgetTester tester, String mode, Finder target) async {
  final scrollable = tester.state<ScrollableState>(find
      .descendant(
        of: find.byKey(Key('screen-$mode')),
        matching: find.byType(Scrollable),
      )
      .first);
  scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

/// Scrolls the current finder tab back to the top.
Future<void> scrollTabToTop(WidgetTester tester, String mode) async {
  tester
      .state<ScrollableState>(find
          .descendant(
            of: find.byKey(Key('screen-$mode')),
            matching: find.byType(Scrollable),
          )
          .first)
      .position
      .jumpTo(0);
  await tester.pumpAndSettle();
}

/// Removes any snack bars (alerts) that could cover a button.
Future<void> clearSnackBars(WidgetTester tester) async {
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger).first)
      .clearSnackBars();
  await tester.pumpAndSettle();
}
