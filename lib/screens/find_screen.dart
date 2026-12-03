import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/target.dart';
import '../painters/direction_painter.dart';
import '../painters/proximity_painter.dart';
import '../services/geo.dart';
import '../services/proximity.dart';
import '../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../widgets/phone_card.dart';

/// Direction and proximity in one screen: an arrow pointing at the target
/// inside rings that fill in as you get closer, with a warmer/colder hint
/// and a "found" state under 5 m.
class FindScreen extends StatefulWidget {
  const FindScreen({super.key});

  /// Arrow rotation in degrees: target bearing minus heading, in (-180, 180].
  static double arrowAngleDeg(double bearingDeg, double headingDeg) =>
      Geo.signedDeltaDeg(headingDeg, bearingDeg);

  static String turnHint(double relativeDeg) {
    final a = relativeDeg.abs().round();
    if (a <= 15) return 'Straight ahead';
    if (a >= 165) return 'Turn around';
    return relativeDeg < 0 ? 'Turn left $a°' : 'Turn right $a°';
  }

  /// Ring diameter: big on tall phones, smaller on short ones so the
  /// distance, signal bars and Walk button below stay on screen.
  static double ringSizeFor(double viewportHeight) =>
      (viewportHeight - 330).clamp(140.0, 260.0);

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> {
  final _tracker = ProximityTracker();
  String? _trackedId;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          _build(context, FindScreen.ringSizeFor(constraints.maxHeight)),
    );
  }

  Widget _build(BuildContext context, double ring) {
    final state = AppScope.of(context);
    final target = state.target!;
    if (_trackedId != target.id) {
      _tracker.reset();
      _trackedId = target.id;
    }
    final distance = state.distanceToPoint(target.position);
    final bearing = state.bearingToPoint(target.position);
    // Someone right above you isn't "found": you need the stairs first.
    final sameFloor = state.userFloor == target.floor;
    final hint = sameFloor ? _tracker.update(distance) : ProximityHint.steady;
    final found = hint == ProximityHint.found;
    final strength = Proximity.signalStrength(distance);
    final bars = Proximity.filledBars(strength);

    return ListView(
      key: const Key('screen-find'),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      children: [
        if (!sameFloor)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${target.isMeetingPoint ? 'The meeting point' : target.name} '
              'is on ${state.venue?.floorName(target.floor) ?? 'another floor'}. '
              'Follow the route on the Map tab to the stairs.',
              key: const Key('floorWarning'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.navy, fontWeight: FontWeight.w600),
            ),
          ),
        if (found)
          _FoundCard(target: target)
        else
          Text(
            Proximity.label(hint),
            key: const Key('proximityHint'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: switch (hint) {
                ProximityHint.warmer => AppColors.clay,
                ProximityHint.colder => AppColors.navy,
                _ => AppColors.outline,
              },
            ),
          ),
        const SizedBox(height: 4),
        // Only this part follows the compass, so turning stays cheap.
        ValueListenableBuilder<double>(
          valueListenable: state.headingChanges,
          builder: (context, heading, _) {
            final angle = FindScreen.arrowAngleDeg(bearing, heading);
            return Column(
              children: [
                Text(
                  found ? ' ' : FindScreen.turnHint(angle),
                  key: const Key('turnHint'),
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 18, color: AppColors.outline),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: ring,
                  height: ring,
                  child: RepaintBoundary(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          key: const Key('proximityRings'),
                          size: Size(ring, ring),
                          painter: ProximityPainter(
                              strength: strength, found: found),
                        ),
                        if (found)
                          Icon(Icons.check_circle,
                              key: const Key('foundIcon'),
                              size: ring * 0.28,
                              color: AppColors.sageDark)
                        else
                          CustomPaint(
                            key: const Key('directionArrow'),
                            size: Size(ring * 0.5, ring * 0.5),
                            painter: DirectionPainter(
                              AppColors.sageDark,
                              angleRad: angle * math.pi / 180,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Text(
          Geo.formatDistance(distance),
          key: const Key('findDistance'),
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.navy),
        ),
        Text(
          '${target.isMeetingPoint ? 'The meeting point' : target.name} is '
          '${Geo.cardinal(bearing)} of you (${bearing.round()}°)',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.sageDark),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < Proximity.bars; i++)
              Container(
                key: Key('signalBar-$i-${i < bars ? 'on' : 'off'}'),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: 12,
                height: 10.0 + i * 7,
                decoration: BoxDecoration(
                  color: i < bars ? AppColors.sageDark : AppColors.background,
                  border: Border.all(color: AppColors.grey),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            const SizedBox(width: 10),
            Flexible(
              child: Text('Signal ${(strength * 100).round()}% (est.)',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.sageDark)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          key: const Key('walkButton'),
          onPressed: found ? null : () => state.walkTowardTarget(),
          icon: const Icon(Icons.directions_walk),
          label: const Text('Walk 3 m closer (simulated)'),
        ),
      ],
    );
  }
}

class _FoundCard extends StatelessWidget {
  const _FoundCard({required this.target});

  final Target target;

  @override
  Widget build(BuildContext context) {
    return PhoneCard(
      key: const Key('proximityFound'),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.sageDark, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                target.isMeetingPoint
                    ? "You're at the meeting point."
                    : 'You found ${target.name}! Look around you.',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.outline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
