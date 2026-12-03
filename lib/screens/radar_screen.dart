import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/target.dart';
import '../painters/radar_painter.dart';
import '../services/geo.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';

/// Heading-up radar of every friend. Tap a dot to make it the target.
class RadarScreen extends StatelessWidget {
  const RadarScreen({super.key});

  /// Radar range: the farthest friend rounded up to 25 m, at least 25 m.
  static double rangeFor(Iterable<double> distances) {
    final farthest = distances.fold<double>(0, math.max);
    return math.max(25, (farthest / 25).ceil() * 25).toDouble();
  }

  static List<RadarBlip> blipsFor(AppState state) {
    final m = state.meetingPoint;
    return [
      for (var i = 0; i < state.friends.length; i++)
        RadarBlip(
          id: state.friends[i].id,
          bearingDeg: state.bearingTo(state.friends[i]),
          distance: state.distanceTo(state.friends[i]),
          color: FriendPalette.at(i),
        ),
      if (m != null)
        RadarBlip(
          id: Target.meetingId,
          bearingDeg: state.bearingToPoint(m.position),
          distance: state.distanceToPoint(m.position),
          color: AppColors.navy,
          square: true,
        ),
    ];
  }

  static void selectBlip(AppState state, String id) => id == Target.meetingId
      ? state.targetMeetingPoint()
      : state.selectFriend(id);

  /// The friend whose dot is nearest [tap], if within [slop] pixels.
  static String? hitTest(
    Size size,
    Offset tap,
    List<RadarBlip> blips, {
    required double headingDeg,
    required double maxRange,
    double slop = 24,
  }) {
    String? best;
    var bestDist = slop;
    for (final b in blips) {
      final pos = RadarPainter.blipPosition(size,
          bearingDeg: b.bearingDeg,
          distance: b.distance,
          headingDeg: headingDeg,
          maxRange: maxRange);
      final d = (pos - tap).distance;
      if (d <= bestDist) {
        bestDist = d;
        best = b.id;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          _build(context, sideFor(constraints.biggest)),
    );
  }

  /// Radar diameter: as wide as the screen allows, but leaving room below
  /// for the friend buttons on short phones.
  static double sideFor(Size viewport) {
    const reserved = 230.0; // heading, hint and two rows of friend buttons
    final byWidth = viewport.width - 32;
    final byHeight = viewport.height - reserved;
    return byWidth.clamp(0.0, byHeight).clamp(180.0, 600.0).toDouble();
  }

  Widget _build(BuildContext context, double side) {
    final state = AppScope.of(context);
    final blips = blipsFor(state);
    final range = rangeFor(blips.map((b) => b.distance));

    return ListView(
      key: const Key('screen-radar'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Nearby friends',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.outline)),
            ),
            Text('Range ${range.round()} m',
                key: const Key('radarRange'),
                style: const TextStyle(color: AppColors.sageDark)),
          ],
        ),
        const SizedBox(height: 4),
        Center(
          child: SizedBox(
            width: side,
            height: side,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                return ValueListenableBuilder<double>(
                  valueListenable: state.headingChanges,
                  builder: (context, heading, _) => GestureDetector(
                    key: const Key('radarCanvas'),
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) {
                      final id = hitTest(size, details.localPosition, blips,
                          headingDeg: heading, maxRange: range);
                      if (id != null) selectBlip(AppScope.read(context), id);
                    },
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: size,
                        painter: RadarPainter(
                          blips: blips,
                          headingDeg: heading,
                          maxRange: range,
                          selectedId: state.target?.id,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Top is the way you face. Tap a dot to find that friend.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.sageDark),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < state.friends.length; i++)
              ChoiceChip(
                key: Key('radarChip-${state.friends[i].id}'),
                visualDensity: VisualDensity.compact,
                selected: state.friends[i].id == state.selectedFriendId,
                onSelected: (_) => state.selectFriend(state.friends[i].id),
                avatar: CircleAvatar(backgroundColor: FriendPalette.at(i)),
                label: Text('${state.friends[i].name} · '
                    '${Geo.formatDistance(blips[i].distance)}'),
              ),
            if (state.meetingPoint != null)
              ChoiceChip(
                key: const Key('radarChip-meeting'),
                selected: state.targetIsMeetingPoint,
                onSelected: (_) => state.targetMeetingPoint(),
                avatar: const Icon(Icons.flag, size: 16, color: AppColors.navy),
                label: Text('Meeting point · '
                    '${Geo.formatDistance(blips.last.distance)}'),
              ),
          ],
        ),
      ],
    );
  }
}
