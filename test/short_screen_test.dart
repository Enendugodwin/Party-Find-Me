// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/screens/find_screen.dart';
import 'package:party_find_me/screens/map_screen.dart';
import 'package:party_find_me/screens/radar_screen.dart';
import 'package:party_find_me/theme/app_colors.dart';

import 'test_helpers.dart';

/// A Pixel 2: 1080x1920 pixels at 2.625, i.e. 411x731 logical pixels.
TestApp pixel2() => TestApp(
      screen: const Size(1080, 1920),
      pixelRatio: 2.625,
    );

void main() {
  test('sizes adapt to the screen height', () {
    expect(MapScreen.mapHeightFor(519), 349);
    expect(MapScreen.mapHeightFor(200), MapScreen.minMapHeight);
    expect(MapScreen.mapHeightFor(2000), MapScreen.maxMapHeight);
    expect(FindScreen.ringSizeFor(515), 185);
    expect(FindScreen.ringSizeFor(900), 260);
    expect(FindScreen.ringSizeFor(300), 140);
    // Limited by height on a short phone, by width on a tall one.
    expect(RadarScreen.sideFor(const Size(411, 519)), 289);
    expect(RadarScreen.sideFor(const Size(411, 900)), 379);
  });

  test('friend colors are distinct, and yours is not a friend color', () {
    final colors = FriendPalette.colors.toSet();
    expect(colors.length, FriendPalette.colors.length);
    expect(colors, isNot(contains(AppColors.you)));
    expect(colors, isNot(contains(AppColors.sageDark)));
  });

  /// The visible body area: below the app bar, above the compass and tabs.
  Rect body(WidgetTester tester) {
    final scaffold = tester.getRect(find.byType(Scaffold).last);
    final appBar = tester.getRect(find.byType(AppBar).last);
    final bottom = tester.getRect(find.byKey(const Key('rotateLeft')));
    return Rect.fromLTRB(
        scaffold.left, appBar.bottom, scaffold.right, bottom.top - 4);
  }

  testWidgets('on a short phone the whole map is on screen', (tester) async {
    final app = pixel2();
    await openShell(tester, app);
    await openTab(tester, 'map');
    final visible = body(tester);
    final map = tester.getRect(find.byType(FlutterMap));
    expect(map.top, greaterThanOrEqualTo(visible.top));
    expect(map.bottom, lessThanOrEqualTo(visible.bottom + 1));
    expect(map.height, greaterThan(250));
    // The floor switch and pin button sit on the map, not above it.
    final floors = tester.getRect(find.byKey(const Key('floor-0')));
    expect(map.contains(floors.center), isTrue);
    expect(
        map.contains(
            tester.getRect(find.byKey(const Key('dropMeetingButton'))).center),
        isTrue);
    expect(
        map.contains(tester.getRect(find.byKey(const Key('mapUser'))).center),
        isTrue);
  });

  testWidgets('on a short phone Find shows the Walk button', (tester) async {
    final app = pixel2();
    await openShell(tester, app);
    await openTab(tester, 'find');
    final visible = body(tester);
    final walk = tester.getRect(find.byKey(const Key('walkButton')));
    expect(walk.bottom, lessThanOrEqualTo(visible.bottom + 1));
    expect(
        find.byKey(const Key('signalBar-0-on')).evaluate().isNotEmpty ||
            find.byKey(const Key('signalBar-0-off')).evaluate().isNotEmpty,
        isTrue);
  });

  testWidgets('on a short phone the radar leaves room for friend buttons',
      (tester) async {
    final app = pixel2();
    await openShell(tester, app);
    final visible = body(tester);
    final chip = tester.getRect(find.byKey(const Key('radarChip-f0')));
    expect(chip.bottom, lessThanOrEqualTo(visible.bottom + 1));
  });

  testWidgets('the compass is one slim row until you open it', (tester) async {
    final app = pixel2();
    await openShell(tester, app);
    expect(find.byKey(const Key('headingSlider')), findsNothing);
    final slim = tester.getRect(find.byKey(const Key('compassToggle')));
    expect(slim.height, lessThan(60));

    await tester.tap(find.byKey(const Key('compassToggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('headingSlider')), findsOneWidget);

    await tester.tap(find.byKey(const Key('compassToggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('headingSlider')), findsNothing);
  });

  testWidgets('welcome keeps Continue visible with the keyboard open',
      (tester) async {
    final app = pixel2();
    // Simulate an open keyboard taking 300 logical pixels.
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 2.625);
    addTearDown(tester.view.resetViewInsets);
    await app.pump(tester);
    final button = tester.getRect(find.byKey(const Key('continueButton')));
    const screenHeight = 1920 / 2.625;
    expect(button.bottom, lessThanOrEqualTo(screenHeight - 300));
  });
}
