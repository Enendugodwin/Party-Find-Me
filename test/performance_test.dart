// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/painters/radar_painter.dart';
import 'package:party_find_me/services/heading_source.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';
import 'package:party_find_me/state/app_scope.dart';
import 'package:party_find_me/state/app_state.dart';
import 'package:party_find_me/theme/app_colors.dart';

void main() {
  testWidgets('turning the compass rebuilds only heading listeners',
      (tester) async {
    final heading = SimulatedHeadingSource();
    final state = AppState(
      repository: SimulatedFriendRepository(autoTick: false),
      headingSource: heading,
    );
    addTearDown(state.dispose);

    var stateBuilds = 0;
    var headingBuilds = 0;
    double? shown;
    await tester.pumpWidget(AppScope(
      state: state,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(children: [
          Builder(builder: (c) {
            AppScope.of(c);
            stateBuilds++;
            return const SizedBox();
          }),
          ValueListenableBuilder<double>(
            valueListenable: state.headingChanges,
            builder: (_, h, __) {
              headingBuilds++;
              shown = h;
              return const SizedBox();
            },
          ),
        ]),
      ),
    ));
    final s0 = stateBuilds;
    final h0 = headingBuilds;

    for (var i = 1; i <= 30; i++) {
      heading.setHeading(i * 3.0);
      await tester.pump();
    }
    await tester.pump();

    expect(stateBuilds, s0, reason: 'map/list screens must not rebuild');
    // Updates landing in the same frame are merged, so expect "some".
    expect(headingBuilds, greaterThan(h0));
    expect(shown, 90);
    expect(state.heading, 90);
  });

  test('radar skips repainting when nothing changed', () {
    RadarPainter p(double h) => RadarPainter(
          blips: const [
            RadarBlip(
                id: 'a', bearingDeg: 10, distance: 5, color: AppColors.sage),
          ],
          headingDeg: h,
          selectedId: 'a',
        );
    expect(p(0).shouldRepaint(p(0)), isFalse);
    expect(p(5).shouldRepaint(p(0)), isTrue);
  });
}
