import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/models/route_plan.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';
import 'package:party_find_me/services/venue_router.dart';

void main() {
  const venue = SimulatedFriendRepository.venue;
  final router = VenueRouter(venue);

  RoutePlan go(double fx, double fy, int ff, double tx, double ty, int tf) =>
      router.route(
        fromX: fx,
        fromY: fy,
        fromFloor: ff,
        toX: tx,
        toY: ty,
        toFloor: tf,
        targetName: 'Maya',
      )!;

  test('every walkway node and edge is valid and connected', () {
    final ids = venue.walkNodes.map((n) => n.id).toSet();
    expect(ids.length, venue.walkNodes.length, reason: 'duplicate ids');
    for (final e in venue.walkEdges) {
      expect(ids, contains(e.a));
      expect(ids, contains(e.b));
    }
    for (final n in venue.walkNodes) {
      expect(venue.containsLocal(n.x, n.y), isTrue, reason: n.id);
    }
    // Every node can reach the entrance.
    for (final n in venue.walkNodes) {
      final r = router.route(
        fromX: n.x,
        fromY: n.y,
        fromFloor: n.floor,
        toX: -45,
        toY: -38,
        toFloor: 0,
        targetName: 'door',
      );
      expect(r, isNotNull, reason: n.id);
    }
  });

  test('straight along one corridor', () {
    final r = go(-15, -22, 0, 15, -22, 0);
    expect(r.length, closeTo(30, 1e-6));
    expect(r.steps.first.text, 'Head east');
    expect(r.steps.first.meters, closeTo(30, 1e-6));
    expect(r.steps.last.kind, StepKind.arrive);
    expect(r.steps.last.text, 'Arrive at Maya');
    expect(r.usesStairs, isFalse);
  });

  test('turns are named after the landmark where they happen', () {
    // From the hallway, north across the dance floor to the stage.
    final r = go(-15, -22, 0, 0, 20, 0);
    final texts = r.steps.map((s) => s.text).toList();
    expect(texts, [
      'Head east',
      'Turn left at Dance floor entrance',
      'Arrive at Maya',
    ]);
    expect(r.steps[0].meters, closeTo(15, 1e-6));
    expect(r.steps[1].meters, closeTo(42, 1e-6));
    expect(r.length, closeTo(57, 1e-6));
  });

  test('routes upstairs use the stairs', () {
    final r = go(-15, -22, 0, 32, -18, 1); // to the balcony bar
    expect(r.usesStairs, isTrue);
    final up = r.steps.firstWhere((s) => s.kind == StepKind.stairsUp);
    expect(up.text, 'Take the stairs up to Mezzanine');
    expect(up.meters, 15);
    expect(r.points.last.floor, 1);
    // Ground run first, then the mezzanine run.
    final runs = r.runs();
    expect(runs.map((x) => x.floor), [0, 1]);
  });

  test('a friend outside is reached through the entrance', () {
    final r = go(0, -22, 0, -72, -60, 0);
    expect(r.goesOutside, isTrue);
    final exit = r.steps.firstWhere((s) => s.kind == StepKind.exit);
    expect(exit.text, startsWith('Leave by the Entrance and walk'));
    expect(r.steps.last.text, 'Arrive at Maya, outside the venue');
    final runs = r.runs();
    expect(runs.last.outside, isTrue);
    expect(runs.first.outside, isFalse);
  });

  test('walking along the route', () {
    final r = go(-15, -22, 0, 15, -22, 0);
    final mid = r.pointAt(10);
    expect(mid.x, closeTo(-5, 1e-6));
    expect(mid.y, closeTo(-22, 1e-6));
    expect(r.pointAt(1000).x, closeTo(15, 1e-6));

    final up = go(-45, 30, 0, -40, 30, 1);
    // Past the stairs means you are upstairs.
    final top = up.pointAt(8 + 15 + 1);
    expect(top.floor, 1);
  });

  test('points off the walkways join the nearest one', () {
    // Standing in the bar zone, east of the walkway, heading for the hall.
    final r = go(52, 22, 0, -15, -22, 0);
    final joined = r.points[1];
    // The nearest walkway point is the bar itself.
    expect(joined.x, closeTo(44, 1e-6));
    expect(joined.y, closeTo(16, 1e-6));
  });

  test('within a few meters the route goes straight there', () {
    final r = go(50, 30, 0, 50, 26, 0);
    expect(r.points, hasLength(2));
    expect(r.length, closeTo(4, 1e-6));
    expect(r.steps.first.text, 'Head south');
  });
}
