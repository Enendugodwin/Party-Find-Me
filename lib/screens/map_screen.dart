// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/friend.dart';
import '../models/geo_point.dart';
import '../models/route_plan.dart';
import '../models/target.dart';
import '../models/venue.dart';
import '../services/geo.dart';
import '../services/map_geometry.dart';
import '../services/route_math.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/osm_map.dart';
import '../widgets/phone_card.dart';

/// Route and venue in one screen: the OpenStreetMap venue view with friends,
/// you, the meeting point, and a live route to whoever you're finding.
///
/// Laid out map-first so it works on short phones: a compact route summary,
/// then a map that fills the rest of the screen with its controls on top.
/// Walk buttons, directions and places follow below the map.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  /// Space the summary takes above the map, used to size the map.
  static const summaryAllowance = 170.0;
  static const minMapHeight = 260.0;
  static const maxMapHeight = 560.0;

  static double mapHeightFor(double viewportHeight) =>
      (viewportHeight - summaryAllowance).clamp(minMapHeight, maxMapHeight);

  static List<Friend> friendsOn(AppState state, int floor) =>
      state.friends.where((f) => f.floor == floor).toList();

  static double distanceToPoi(AppState state, Poi poi) {
    final p = Geo.offset(state.venue!.origin, north: poi.y, east: poi.x);
    return Geo.distanceMeters(state.userPosition, p);
  }

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  int? _floor;

  /// True after "Drop pin": the next map tap places the meeting point.
  bool _placingMeeting = false;

  void _onMapTap(AppState state, Venue venue, int floor, LatLng point) {
    if (!MapGeometry.venueBounds(venue).contains(point)) return;
    final p = GeoPoint(point.latitude, point.longitude);
    if (_placingMeeting) {
      final l = Geo.toLocal(venue.origin, p);
      state.setMeetingPoint(
        position: p,
        floor: floor,
        label: venue.labelFor(l.east, l.north, floor),
      );
      setState(() => _placingMeeting = false);
      return;
    }
    if (floor == state.userFloor) state.setUserPosition(p);
  }

  void _toggleMeetingAt(AppState state, Poi poi) {
    if (state.meetingPoint?.poiId == poi.id) {
      state.clearMeetingPoint();
    } else {
      state.setMeetingAtPoi(poi);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final venue = state.venue!;
    final target = state.target!;
    // Open on your floor, like a sat-nav: the route starts here.
    final floor = _floor ?? state.userFloor;
    final meeting = state.meetingPoint;
    final onUserFloor = floor == state.userFloor;
    final targetElsewhere = target.floor != floor;
    final userPoint = MapGeometry.latLng(state.userPosition);
    final hidden = state.sharingPaused;
    final route = state.route;
    final runs = route?.runs() ?? const [];
    final otherFloors = {
      for (final r in runs)
        if (r.floor != floor) r.floor,
    };

    LatLng at(RoutePoint p) => MapGeometry.venuePoint(venue, p.x, p.y);

    final lines = <Polyline>[
      if (route != null)
        for (final r in runs)
          if (r.floor == floor)
            Polyline(
              points: [for (final p in r.points) at(p)],
              color: AppColors.navy,
              strokeWidth: 6,
              borderColor: Colors.white,
              borderStrokeWidth: 2,
              pattern: r.outside
                  ? StrokePattern.dashed(segments: const [10, 8])
                  : const StrokePattern.solid(),
            )
          else if (onUserFloor && target.floor == floor)
            // No walkway data: fall back to a straight line.
            Polyline(
              points: [userPoint, MapGeometry.latLng(target.position)],
              color: AppColors.navy,
              strokeWidth: 4,
              borderColor: AppColors.card,
              borderStrokeWidth: 1.5,
            ),
    ];
    final stairs = [
      if (route != null)
        for (final p in route.points)
          if (p.kind == RoutePointKind.stairs && p.floor == floor) p,
    ];

    final hint = [
      // "You are on this floor" goes without saying; only say where you
      // are when looking at another floor.
      if (!onUserFloor) 'You are on ${venue.floorName(state.userFloor)}.',
      if (targetElsewhere)
        '${target.isMeetingPoint ? 'The meeting point' : target.name} '
            'is on ${venue.floorName(target.floor)}.',
      // Your own floor is covered above; this is for the stairs ahead.
      for (final f in otherFloors)
        if (f != state.userFloor)
          'Your route continues on ${venue.floorName(f)}.',
    ].join(' ');
    final tapHint = _placingMeeting
        ? 'Tap the map where everyone should meet.'
        : onUserFloor
            ? 'Tap the map to move yourself (simulated GPS).'
            : 'Switch to ${venue.floorName(state.userFloor)} to move yourself.';

    final map = OsmMap(
      key: const Key('venueMap'),
      bounds: MapGeometry.venueBounds(venue),
      // Room for the floor switch (top left), zoom buttons (right) and the
      // hint box (bottom), so none of them cover the venue.
      fitPadding: const EdgeInsets.fromLTRB(12, 92, 56, 72),
      onTap: (point) => _onMapTap(state, venue, floor, point),
      layers: [
        PolygonLayer(polygons: [
          // A mostly solid floor plan hides street detail inside the
          // building, like indoor maps in Google Maps.
          Polygon(
            points: MapGeometry.venueOutline(venue),
            color: AppColors.card.withValues(alpha: 0.93),
            borderColor: AppColors.outline,
            borderStrokeWidth: 2.5,
          ),
          for (final z in venue.floors[floor].zones)
            Polygon(
              points: MapGeometry.zoneOutline(venue, z),
              color: _zoneColor(z.kind),
              borderColor: AppColors.outline.withValues(alpha: 0.6),
              borderStrokeWidth: 1,
              label: z.name,
              labelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.outline,
              ),
            ),
        ]),
        if (lines.isNotEmpty) PolylineLayer(polylines: lines),
        MarkerLayer(markers: [
          for (final p in stairs)
            Marker(
              point: at(p),
              width: 26,
              height: 26,
              child: const _StairsPin(key: Key('mapStairs')),
            ),
          for (final poi in venue.poisOnFloor(floor))
            // The meeting flag replaces the pin of the place it is at.
            if (meeting?.poiId != poi.id)
              Marker(
                point: MapGeometry.venuePoint(venue, poi.x, poi.y),
                width: 22,
                height: 22,
                child: GestureDetector(
                  key: Key('mapPoi-${poi.id}'),
                  onTap: () => _toggleMeetingAt(state, poi),
                  child: _PoiPin(poi: poi),
                ),
              ),
          if (meeting != null && meeting.floor == floor)
            Marker(
              point: MapGeometry.latLng(meeting.position),
              width: 30,
              height: 30,
              child: GestureDetector(
                key: const Key('mapMeeting'),
                onTap: state.targetMeetingPoint,
                child: _MeetingPin(
                  label: meeting.label,
                  selected: state.targetIsMeetingPoint,
                ),
              ),
            ),
          for (final f in MapScreen.friendsOn(state, floor))
            Marker(
              point: MapGeometry.latLng(f.position),
              width: 30,
              height: 30,
              child: GestureDetector(
                key: Key('mapFriend-${f.id}'),
                onTap: () => state.selectFriend(f.id),
                child: MapDot(
                  color: FriendPalette.at(state.indexOfFriend(f.id)),
                  size: 22,
                  initial: f.name[0],
                  // Full names only for the person you're finding, so
                  // labels don't pile up when people stand close together.
                  label: f.id == state.selectedFriendId ? f.name : null,
                  selected: f.id == state.selectedFriendId,
                ),
              ),
            ),
          if (onUserFloor)
            Marker(
              point: userPoint,
              width: 30,
              height: 30,
              child: MapDot(
                key: const Key('mapUser'),
                color: hidden ? AppColors.grey : AppColors.you,
                size: 20,
                label: hidden ? 'You (hidden)' : 'You',
                labelColor: AppColors.you,
              ),
            ),
        ]),
      ],
      overlays: [
        Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FloorSwitch(
                  venue: venue,
                  floor: floor,
                  onChanged: (f) => setState(() => _floor = f),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PillButton(
                      key: const Key('dropMeetingButton'),
                      icon: _placingMeeting ? Icons.close : Icons.flag_outlined,
                      label: _placingMeeting ? 'Cancel' : 'Drop pin',
                      highlighted: _placingMeeting,
                      onPressed: () =>
                          setState(() => _placingMeeting = !_placingMeeting),
                    ),
                    if (meeting != null) ...[
                      const SizedBox(width: 6),
                      _PillButton(
                        key: const Key('clearMeetingButton'),
                        icon: Icons.wrong_location_outlined,
                        label: 'Clear pin',
                        onPressed: state.clearMeetingPoint,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            // Sits above the OpenStreetMap credit in the bottom-right corner.
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: _placingMeeting
                      ? AppColors.navy
                      : AppColors.card.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.grey),
                ),
                child: Text(
                  tapHint,
                  key: const Key('venueTapHint'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: _placingMeeting ? Colors.white : AppColors.sageDark,
                    fontWeight:
                        _placingMeeting ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        key: const Key('screen-map'),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
        children: [
          // Floor messages live in the summary, so on the map only a
          // one-line tip covers the venue.
          _RouteSummary(target: target, hint: hint),
          const SizedBox(height: 8),
          Container(
            height: MapScreen.mapHeightFor(constraints.maxHeight),
            decoration: BoxDecoration(
              border: Border.all(
                color: _placingMeeting ? AppColors.navy : AppColors.outline,
                width: _placingMeeting ? 3 : 1.5,
              ),
              borderRadius: BorderRadius.circular(17),
            ),
            child: map,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const Key('routeWalkButton'),
                  onPressed: () => state.walkTowardTarget(),
                  icon: const Icon(Icons.directions_walk),
                  label: const Text('Walk 3 m'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('routeRestart'),
                  onPressed: () => target.isMeetingPoint
                      ? state.targetMeetingPoint()
                      : state.selectFriend(target.id),
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Restart'),
                ),
              ),
            ],
          ),
          if (route != null) ...[
            const SizedBox(height: 12),
            _Directions(route: route),
          ],
          const SizedBox(height: 12),
          const Text('Meet at a place',
              style: TextStyle(
                  fontWeight: FontWeight.w700, color: AppColors.outline)),
          for (final poi in venue.poisOnFloor(floor))
            ListTile(
              key: Key('poi-${poi.id}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                meeting?.poiId == poi.id ? Icons.flag : Icons.outlined_flag,
                color: meeting?.poiId == poi.id
                    ? AppColors.navy
                    : AppColors.outline,
              ),
              title: Text(poi.name),
              subtitle: Text(
                  '${Geo.formatDistance(MapScreen.distanceToPoi(state, poi))} from you'),
              trailing: meeting?.poiId == poi.id
                  ? const Text('Meeting point',
                      style: TextStyle(color: AppColors.navy))
                  : null,
              onTap: () => _toggleMeetingAt(state, poi),
            ),
        ],
      ),
    );
  }

  Color _zoneColor(PoiKind kind) => switch (kind) {
        PoiKind.stage => AppColors.sage.withValues(alpha: 0.55),
        PoiKind.bar => AppColors.beige.withValues(alpha: 0.75),
        PoiKind.lounge => AppColors.lavender.withValues(alpha: 0.35),
        PoiKind.entrance => AppColors.grey.withValues(alpha: 0.6),
        _ => AppColors.grey.withValues(alpha: 0.4),
      };
}

/// Compact floor picker drawn on top of the map.
class _FloorSwitch extends StatelessWidget {
  const _FloorSwitch({
    required this.venue,
    required this.floor,
    required this.onChanged,
  });

  final Venue venue;
  final int floor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      elevation: 2,
      borderRadius: BorderRadius.circular(20),
      child: SegmentedButton<int>(
        style: SegmentedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          selectedBackgroundColor: AppColors.sage.withValues(alpha: 0.6),
        ),
        segments: [
          for (var i = 0; i < venue.floors.length; i++)
            ButtonSegment<int>(
              value: i,
              label: Text(venue.floors[i].name, key: Key('floor-$i')),
            ),
        ],
        selected: {floor},
        showSelectedIcon: false,
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? Colors.white : AppColors.outline;
    return Material(
      color: highlighted ? AppColors.navy : AppColors.card,
      elevation: 2,
      shape: StadiumBorder(
        side: BorderSide(
            color: highlighted ? AppColors.navy : AppColors.outline,
            width: 1.2),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Walking distance, arrival time, progress and the next turn, plus any
/// floor message ("Sam is on Mezzanine").
class _RouteSummary extends StatelessWidget {
  const _RouteSummary({required this.target, this.hint = ''});

  final Target target;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final route = state.route;
    final distance = state.walkingDistance!;
    final start = state.routeStartDistance ?? distance;
    final progress = RouteMath.progress(start: start, current: distance);
    final filled = RouteMath.filledSegments(progress);
    final eta = RouteMath.etaSeconds(distance);
    // The step you're on, and the one after it (the next instruction).
    final now = route == null || route.steps.isEmpty ? null : route.steps.first;
    final next =
        route != null && route.steps.length > 1 ? route.steps[1] : null;

    return PhoneCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  Geo.formatDistance(distance),
                  key: const Key('routeDistance'),
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy),
                ),
                const Text('  ·  ',
                    style: TextStyle(color: AppColors.sageDark)),
                Flexible(
                  child: Text(
                    RouteMath.formatEta(eta),
                    key: const Key('routeEta'),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.outline),
                  ),
                ),
                const Spacer(),
                for (var i = 0; i < RouteMath.segments; i++)
                  Container(
                    key: Key('routeSegment-$i-${i < filled ? 'on' : 'off'}'),
                    margin: const EdgeInsets.only(left: 2),
                    width: 6,
                    height: 12,
                    decoration: BoxDecoration(
                      color: i < filled ? AppColors.navy : AppColors.background,
                      border: Border.all(color: AppColors.grey),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                const SizedBox(width: 6),
                Text(
                  '${(progress * 100).round()}%',
                  key: const Key('routeProgress'),
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.sageDark),
                ),
              ],
            ),
            Text(
              target.isMeetingPoint
                  ? 'Route to the meeting point'
                  : 'Route to ${target.name}',
              key: const Key('routeTitle'),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.sageDark),
            ),
            if (hint.isNotEmpty)
              Text(
                hint,
                key: const Key('venueHint'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy),
              ),
            if (now != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(_stepIcon((next ?? now).kind),
                      color: AppColors.navy, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      next == null
                          ? now.text
                          : next.kind == StepKind.arrive
                              ? '${next.text} in ${Geo.formatDistance(now.meters)}'
                              : '${now.text}, then: ${next.text} '
                                  'in ${Geo.formatDistance(now.meters)}',
                      key: const Key('nextStep'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.outline),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The full turn-by-turn list, like the directions panel in Google Maps.
class _Directions extends StatelessWidget {
  const _Directions({required this.route});

  final RoutePlan route;

  @override
  Widget build(BuildContext context) {
    return PhoneCard(
      key: const Key('directions'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Directions · ${Geo.formatDistance(route.length)} walk',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.outline),
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < route.steps.length; i++)
              ListTile(
                key: Key('step-$i'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(_stepIcon(route.steps[i].kind),
                    color: i == 0 ? AppColors.navy : AppColors.outline),
                title: Text(route.steps[i].text,
                    style: TextStyle(
                        fontWeight:
                            i == 0 ? FontWeight.w700 : FontWeight.w400)),
                trailing: route.steps[i].meters > 0
                    ? Text(Geo.formatDistance(route.steps[i].meters),
                        style: const TextStyle(color: AppColors.sageDark))
                    : null,
              ),
            const Text(
              'Routes follow the venue\'s walkways. Times assume a crowd.',
              style: TextStyle(fontSize: 12, color: AppColors.sageDark),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

IconData _stepIcon(StepKind k) => switch (k) {
      StepKind.head => Icons.straight,
      StepKind.straight => Icons.straight,
      StepKind.slightLeft => Icons.turn_slight_left,
      StepKind.slightRight => Icons.turn_slight_right,
      StepKind.left => Icons.turn_left,
      StepKind.right => Icons.turn_right,
      StepKind.turnAround => Icons.u_turn_left,
      StepKind.stairsUp => Icons.stairs_outlined,
      StepKind.stairsDown => Icons.stairs_outlined,
      StepKind.exit => Icons.logout,
      StepKind.arrive => Icons.flag,
    };

class _StairsPin extends StatelessWidget {
  const _StairsPin({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.navy, width: 2),
      ),
      child: const Icon(Icons.stairs_outlined, size: 16, color: AppColors.navy),
    );
  }
}

class _PoiPin extends StatelessWidget {
  const _PoiPin({required this.poi});

  final Poi poi;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.outline, width: 1.5),
      ),
      child: Icon(
        switch (poi.kind) {
          PoiKind.bar => Icons.local_bar,
          PoiKind.stage => Icons.music_note,
          PoiKind.entrance => Icons.door_front_door_outlined,
          PoiKind.restroom => Icons.wc,
          PoiKind.lounge => Icons.weekend_outlined,
          PoiKind.other => Icons.place,
        },
        size: 13,
        color: AppColors.outline,
      ),
    );
  }
}

class _MeetingPin extends StatelessWidget {
  const _MeetingPin({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: selected ? AppColors.beige : AppColors.outline,
              width: selected ? 3 : 1.5,
            ),
          ),
          child: const Icon(Icons.flag, size: 16, color: Colors.white),
        ),
        Positioned(
          bottom: 30,
          left: -60,
          right: -60,
          child: Center(child: MapCaption(label, color: AppColors.navy)),
        ),
      ],
    );
  }
}
