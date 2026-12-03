import 'dart:math' as math;

import '../models/route_plan.dart';
import '../models/venue.dart';
import '../models/walkway.dart';
import 'geo.dart';

/// Finds walking routes along a venue's walkways and writes directions.
class VenueRouter {
  VenueRouter(this.venue) {
    for (final n in venue.walkNodes) {
      _nodes[n.id] = n;
      _adj[n.id] = [];
    }
    for (final e in venue.walkEdges) {
      final a = _nodes[e.a];
      final b = _nodes[e.b];
      if (a == null || b == null) continue;
      final cost = e.cost ?? _dist(a.x, a.y, b.x, b.y);
      _adj[e.a]!.add((to: e.b, cost: cost));
      _adj[e.b]!.add((to: e.a, cost: cost));
    }
  }

  final Venue venue;
  final Map<String, WalkNode> _nodes = {};
  final Map<String, List<({String to, double cost})>> _adj = {};

  /// Turns sharper than this start a new direction step.
  static const turnThresholdDeg = 35.0;

  /// Closer than this on the same floor, the route goes straight there.
  static const directMeters = 8.0;

  static double _dist(double x1, double y1, double x2, double y2) =>
      math.sqrt((x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2));

  /// Route from ([fromX], [fromY]) on [fromFloor] to ([toX], [toY]) on
  /// [toFloor]. A target outside the building is reached via the entrance.
  /// Returns null if the venue has no walkways on a needed floor.
  RoutePlan? route({
    required double fromX,
    required double fromY,
    required int fromFloor,
    required double toX,
    required double toY,
    required int toFloor,
    required String targetName,
  }) {
    final outside = !venue.containsLocal(toX, toY);

    // Nearly there: skip the walkways and go straight.
    if (!outside &&
        fromFloor == toFloor &&
        _dist(fromX, fromY, toX, toY) <= directMeters) {
      final pts = [
        RoutePoint(fromX, fromY, fromFloor, kind: RoutePointKind.start),
        RoutePoint(toX, toY, toFloor,
            kind: RoutePointKind.end, label: targetName),
      ];
      final lengths = [_dist(fromX, fromY, toX, toY)];
      return RoutePlan(
        points: pts,
        segmentLengths: lengths,
        steps: _directions(pts, lengths, targetName),
      );
    }

    final start = _snap(fromX, fromY, fromFloor);
    if (start == null) return null;

    // Where the indoor part ends: the target's walkway, or the entrance.
    final _Snap? end;
    if (outside) {
      final door = _nodes[venue.entranceNodeId];
      if (door == null) return null;
      end = _Snap.node(door);
    } else {
      end = _snap(toX, toY, toFloor);
      if (end == null) return null;
    }

    final path = _shortestPath(start, end);
    if (path == null) return null;

    final pts = <RoutePoint>[
      RoutePoint(fromX, fromY, fromFloor, kind: RoutePointKind.start),
      ...path,
    ];
    if (outside) {
      pts.add(RoutePoint(toX, toY, 0,
          kind: RoutePointKind.outside, label: targetName));
    } else {
      pts.add(RoutePoint(toX, toY, toFloor,
          kind: RoutePointKind.end, label: targetName));
    }
    final cleaned = _dropDuplicates(pts);
    final lengths = <double>[];
    for (var i = 0; i + 1 < cleaned.length; i++) {
      lengths.add(_legLength(cleaned[i], cleaned[i + 1]));
    }
    return RoutePlan(
      points: cleaned,
      segmentLengths: lengths,
      steps: _directions(cleaned, lengths, targetName),
    );
  }

  double _legLength(RoutePoint a, RoutePoint b) {
    if (a.floor == b.floor) return RoutePlan.distance(a, b);
    // A floor change: use the cost of the staircase at this spot.
    for (final e in venue.walkEdges.where((e) => e.stairs)) {
      final na = _nodes[e.a];
      final nb = _nodes[e.b];
      if (na == null || nb == null) continue;
      final matches = (na.floor == a.floor && nb.floor == b.floor) ||
          (na.floor == b.floor && nb.floor == a.floor);
      if (matches && _dist(na.x, na.y, a.x, a.y) < 1) {
        return e.cost ?? 10;
      }
    }
    return 10;
  }

  // ---- Snapping onto the network ----------------------------------------

  _Snap? _snap(double x, double y, int floor) {
    _Snap? best;
    var bestD = double.infinity;
    for (final e in venue.walkEdges) {
      if (e.stairs) continue;
      final a = _nodes[e.a];
      final b = _nodes[e.b];
      if (a == null || b == null || a.floor != floor || b.floor != floor) {
        continue;
      }
      final dx = b.x - a.x;
      final dy = b.y - a.y;
      final len2 = dx * dx + dy * dy;
      var t = len2 == 0 ? 0.0 : ((x - a.x) * dx + (y - a.y) * dy) / len2;
      t = t.clamp(0.0, 1.0);
      final px = a.x + dx * t;
      final py = a.y + dy * t;
      final d = _dist(x, y, px, py);
      if (d < bestD) {
        bestD = d;
        best = _Snap(a, b, px, py, floor);
      }
    }
    return best;
  }

  // ---- Dijkstra with two temporary nodes ----------------------------------

  static const _s = '__start';
  static const _t = '__end';

  List<RoutePoint>? _shortestPath(_Snap from, _Snap to) {
    final extra = <String, List<({String to, double cost})>>{
      _s: [],
      _t: [],
    };
    void link(String u, String v, double c) {
      (extra[u] ??= []).add((to: v, cost: c));
      (extra[v] ??= []).add((to: u, cost: c));
    }

    for (final n in from.ends) {
      link(_s, n.id, _dist(from.x, from.y, n.x, n.y));
    }
    for (final n in to.ends) {
      link(_t, n.id, _dist(to.x, to.y, n.x, n.y));
    }
    // Both on the same stretch of walkway: walk straight along it.
    if (from.sameEdge(to)) link(_s, _t, _dist(from.x, from.y, to.x, to.y));

    List<({String to, double cost})> neighbours(String id) =>
        [...?_adj[id], ...?extra[id]];

    final dist = <String, double>{_s: 0};
    final prev = <String, String>{};
    final done = <String>{};
    while (true) {
      String? u;
      var best = double.infinity;
      dist.forEach((k, v) {
        if (!done.contains(k) && v < best) {
          best = v;
          u = k;
        }
      });
      if (u == null) return null;
      if (u == _t) break;
      done.add(u!);
      for (final e in neighbours(u!)) {
        final nd = best + e.cost;
        if (nd < (dist[e.to] ?? double.infinity)) {
          dist[e.to] = nd;
          prev[e.to] = u!;
        }
      }
    }

    final ids = <String>[];
    for (String? at = _t; at != null; at = prev[at]) {
      ids.add(at);
    }
    final ordered = ids.reversed.toList();

    final out = <RoutePoint>[];
    for (var i = 0; i < ordered.length; i++) {
      final id = ordered[i];
      if (id == _s) {
        out.add(RoutePoint(from.x, from.y, from.floor));
      } else if (id == _t) {
        out.add(RoutePoint(to.x, to.y, to.floor, label: to.node?.label));
      } else {
        final n = _nodes[id]!;
        final next = i + 1 < ordered.length ? _nodes[ordered[i + 1]] : null;
        final prevNode = i > 0 ? _nodes[ordered[i - 1]] : null;
        final onStairs = (next != null && next.floor != n.floor) ||
            (prevNode != null && prevNode.floor != n.floor);
        out.add(RoutePoint(n.x, n.y, n.floor,
            kind: onStairs ? RoutePointKind.stairs : RoutePointKind.walkway,
            label: n.label));
      }
    }
    return out;
  }

  /// Removes back-to-back points at the same spot, keeping the start and the
  /// end point (and its label).
  static List<RoutePoint> _dropDuplicates(List<RoutePoint> pts) {
    final out = <RoutePoint>[];
    for (final p in pts) {
      if (out.isNotEmpty &&
          p.kind != RoutePointKind.outside &&
          out.last.floor == p.floor &&
          RoutePlan.distance(out.last, p) < 0.3) {
        if (p.kind == RoutePointKind.end) {
          if (out.last.kind == RoutePointKind.start) {
            out.add(p);
          } else {
            out[out.length - 1] = p;
          }
        }
        continue;
      }
      out.add(p);
    }
    return out;
  }

  // ---- Directions ------------------------------------------------------------

  static double _bearing(RoutePoint a, RoutePoint b) =>
      Geo.normalizeDeg(math.atan2(b.x - a.x, b.y - a.y) * 180 / math.pi);

  List<RouteStep> _directions(
      List<RoutePoint> pts, List<double> lengths, String targetName) {
    final steps = <RouteStep>[];
    double? heading;
    var kind = StepKind.head;
    var text = '';
    var meters = 0.0;

    void flush() {
      if (meters > 0.5 || kind != StepKind.head) {
        steps.add(RouteStep(kind, text, meters));
      }
      meters = 0;
    }

    for (var i = 0; i + 1 < pts.length; i++) {
      final a = pts[i];
      final b = pts[i + 1];
      final len = lengths[i];

      if (a.floor != b.floor) {
        if (heading != null) flush();
        final up = b.floor > a.floor;
        steps.add(RouteStep(
          up ? StepKind.stairsUp : StepKind.stairsDown,
          'Take the stairs ${up ? 'up' : 'down'} to '
          '${venue.floorName(b.floor)}',
          len,
        ));
        heading = null;
        continue;
      }

      if (b.kind == RoutePointKind.outside) {
        if (heading != null) flush();
        steps.add(RouteStep(
          StepKind.exit,
          'Leave by the ${a.label ?? 'exit'} and walk '
          '${Geo.formatDistance(len)} outside',
          len,
        ));
        heading = null;
        continue;
      }

      if (len < 0.3) continue;
      final h = _bearing(a, b);
      if (heading == null) {
        if (steps.isNotEmpty && meters > 0) flush();
        kind = StepKind.head;
        text = 'Head ${_compass(h)}';
        meters = len;
      } else {
        final turn = Geo.signedDeltaDeg(heading, h);
        if (turn.abs() < turnThresholdDeg) {
          meters += len;
        } else {
          flush();
          kind = _turnKind(turn);
          final where = _placeName(a);
          text = '${_turnText(kind)}${where == null ? '' : ' at $where'}';
          meters = len;
        }
      }
      heading = h;
    }
    if (heading != null) flush();

    final last = pts.last;
    steps.add(RouteStep(
      StepKind.arrive,
      last.kind == RoutePointKind.outside
          ? 'Arrive at $targetName, outside the venue'
          : 'Arrive at $targetName',
      0,
    ));
    return steps;
  }

  /// A landmark for a turn: the walkway point's own name, else the zone it
  /// is in, else nothing.
  String? _placeName(RoutePoint p) {
    if (p.label != null) return p.label;
    final d = venue.describe(p.x, p.y, p.floor);
    return d.inZone ? d.name : null;
  }

  static StepKind _turnKind(double turn) {
    final a = turn.abs();
    if (a >= 150) return StepKind.turnAround;
    if (a < 60) return turn < 0 ? StepKind.slightLeft : StepKind.slightRight;
    return turn < 0 ? StepKind.left : StepKind.right;
  }

  static String _turnText(StepKind k) => switch (k) {
        StepKind.slightLeft => 'Bear left',
        StepKind.slightRight => 'Bear right',
        StepKind.left => 'Turn left',
        StepKind.right => 'Turn right',
        StepKind.turnAround => 'Turn around',
        _ => 'Continue',
      };

  static String _compass(double deg) => switch (Geo.cardinal(deg)) {
        'N' => 'north',
        'NE' => 'northeast',
        'E' => 'east',
        'SE' => 'southeast',
        'S' => 'south',
        'SW' => 'southwest',
        'W' => 'west',
        _ => 'northwest',
      };
}

class _Snap {
  _Snap(WalkNode a, WalkNode b, this.x, this.y, this.floor)
      : ends = [a, b],
        node = null;

  _Snap.node(WalkNode n)
      : ends = [n],
        x = n.x,
        y = n.y,
        floor = n.floor,
        node = n;

  final List<WalkNode> ends;
  final double x;
  final double y;
  final int floor;

  /// Set when snapping straight to a node (the entrance).
  final WalkNode? node;

  bool sameEdge(_Snap other) =>
      ends.length == 2 &&
      other.ends.length == 2 &&
      ends.map((n) => n.id).toSet().containsAll(other.ends.map((n) => n.id));
}
