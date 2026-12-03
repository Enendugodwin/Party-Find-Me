import 'dart:math' as math;

enum RoutePointKind { start, walkway, stairs, outside, end }

/// One corner of a route, in venue-local meters.
class RoutePoint {
  const RoutePoint(this.x, this.y, this.floor,
      {this.kind = RoutePointKind.walkway, this.label});

  final double x;
  final double y;
  final int floor;
  final RoutePointKind kind;
  final String? label;
}

enum StepKind {
  head,
  straight,
  slightLeft,
  slightRight,
  left,
  right,
  turnAround,
  stairsUp,
  stairsDown,
  exit,
  arrive,
}

/// One line of turn-by-turn directions.
class RouteStep {
  const RouteStep(this.kind, this.text, this.meters);

  final StepKind kind;
  final String text;

  /// Distance covered by this step. Zero for "arrive".
  final double meters;
}

/// A walking route through the venue.
class RoutePlan {
  RoutePlan({
    required this.points,
    required this.segmentLengths,
    required this.steps,
  }) : length = segmentLengths.fold(0.0, (a, b) => a + b);

  /// Corners from you to the target. Consecutive points on different floors
  /// are a stairs climb.
  final List<RoutePoint> points;

  /// Walking length of each leg between consecutive [points].
  final List<double> segmentLengths;

  final List<RouteStep> steps;

  /// Total walking distance in meters.
  final double length;

  bool get usesStairs => steps
      .any((s) => s.kind == StepKind.stairsUp || s.kind == StepKind.stairsDown);

  bool get goesOutside => points.any((p) => p.kind == RoutePointKind.outside);

  /// Where you'd be after walking [meters] along the route. Stairs are taken
  /// in one go: a position part-way up counts as the top.
  RoutePoint pointAt(double meters) {
    if (meters <= 0) return points.first;
    var left = meters;
    for (var i = 0; i < segmentLengths.length; i++) {
      final a = points[i];
      final b = points[i + 1];
      final len = segmentLengths[i];
      if (left >= len) {
        left -= len;
        continue;
      }
      if (a.floor != b.floor) return b;
      final f = len == 0 ? 1.0 : left / len;
      return RoutePoint(a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f, a.floor);
    }
    return points.last;
  }

  /// Unbroken runs of points on one floor, for drawing. Each run is either
  /// all indoors or the final outdoor leg.
  List<({int floor, bool outside, List<RoutePoint> points})> runs() {
    final out = <({int floor, bool outside, List<RoutePoint> points})>[];
    var current = <RoutePoint>[points.first];
    var outside = false;
    for (var i = 1; i < points.length; i++) {
      final p = points[i];
      final prev = points[i - 1];
      final isOutside = p.kind == RoutePointKind.outside;
      if (p.floor != prev.floor || isOutside != outside) {
        if (current.length > 1) {
          out.add((floor: prev.floor, outside: outside, points: current));
        }
        // A floor change starts a fresh run; an outdoor leg starts at the door.
        current =
            p.floor != prev.floor ? <RoutePoint>[p] : <RoutePoint>[prev, p];
        outside = isOutside;
      } else {
        current.add(p);
      }
    }
    if (current.length > 1) {
      out.add((floor: current.last.floor, outside: outside, points: current));
    }
    return out;
  }

  static double distance(RoutePoint a, RoutePoint b) =>
      math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));
}
