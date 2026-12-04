// Property-based tests for VenueRouter.
//
// Each property is checked against many random start/target pairs inside the
// venue, on any floor. The generator is seeded so failures are reproducible:
// the failing case's seed and coordinates are printed in the reason.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/models/route_plan.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';
import 'package:party_find_me/services/venue_router.dart';

const _cases = 300;
const _eps = 1e-6;

class _Case {
  _Case(this.seed, this.fx, this.fy, this.ff, this.tx, this.ty, this.tf);
  final int seed;
  final double fx, fy, tx, ty;
  final int ff, tf;

  @override
  String toString() => 'seed $seed: from ($fx, $fy) floor $ff '
      'to ($tx, $ty) floor $tf';
}

void main() {
  const venue = SimulatedFriendRepository.venue;
  final router = VenueRouter(venue);

  Iterable<_Case> cases() sync* {
    for (var seed = 0; seed < _cases; seed++) {
      final r = math.Random(seed);
      double coord(double half) =>
          ((r.nextDouble() * 2 - 1) * half * 0.95 * 10).roundToDouble() / 10;
      int floor() => r.nextInt(venue.floors.length);
      yield _Case(seed, coord(venue.halfWidth), coord(venue.halfHeight),
          floor(), coord(venue.halfWidth), coord(venue.halfHeight), floor());
    }
  }

  RoutePlan? plan(_Case c) => router.route(
        fromX: c.fx,
        fromY: c.fy,
        fromFloor: c.ff,
        toX: c.tx,
        toY: c.ty,
        toFloor: c.tf,
        targetName: 'Sam',
      );

  test('a route exists between any two points inside the venue', () {
    for (final c in cases()) {
      expect(plan(c), isNotNull, reason: '$c');
    }
  });

  test('a route starts at you and ends at the target', () {
    for (final c in cases()) {
      final r = plan(c)!;
      expect(r.points.first.x, closeTo(c.fx, _eps), reason: '$c');
      expect(r.points.first.y, closeTo(c.fy, _eps), reason: '$c');
      expect(r.points.first.floor, c.ff, reason: '$c');
      expect(r.points.last.x, closeTo(c.tx, _eps), reason: '$c');
      expect(r.points.last.y, closeTo(c.ty, _eps), reason: '$c');
      expect(r.points.last.floor, c.tf, reason: '$c');
    }
  });

  test('a same-floor route is never shorter than the straight line', () {
    for (final c in cases().where((c) => c.ff == c.tf)) {
      final r = plan(c)!;
      final straight = math.sqrt(math.pow(c.tx - c.fx, 2) + math.pow(c.ty - c.fy, 2));
      expect(r.length, greaterThanOrEqualTo(straight - _eps), reason: '$c');
    }
  });

  test('leg lengths match the corners they join and add up to the total', () {
    for (final c in cases()) {
      final r = plan(c)!;
      expect(r.segmentLengths.length, r.points.length - 1, reason: '$c');
      for (var i = 0; i < r.segmentLengths.length; i++) {
        final a = r.points[i], b = r.points[i + 1];
        expect(r.segmentLengths[i], greaterThanOrEqualTo(0), reason: '$c');
        if (a.floor == b.floor) {
          expect(r.segmentLengths[i], closeTo(RoutePlan.distance(a, b), 1e-6),
              reason: '$c leg $i');
        }
      }
      final sum = r.segmentLengths.fold(0.0, (s, x) => s + x);
      expect(r.length, closeTo(sum, 1e-6), reason: '$c');
    }
  });

  test('stairs are used exactly when the floors differ', () {
    for (final c in cases()) {
      expect(plan(c)!.usesStairs, c.ff != c.tf, reason: '$c');
    }
  });

  test('directions end with "Arrive at" the target', () {
    for (final c in cases()) {
      final last = plan(c)!.steps.last;
      expect(last.kind, StepKind.arrive, reason: '$c');
      expect(last.text, 'Arrive at Sam', reason: '$c');
    }
  });

  test('walking along a route never leaves it or jumps ahead', () {
    for (final c in cases()) {
      final r = plan(c)!;
      final start = r.pointAt(0), end = r.pointAt(r.length + 1);
      expect(start.x, closeTo(r.points.first.x, _eps), reason: '$c');
      expect(end.x, closeTo(r.points.last.x, _eps), reason: '$c');
      expect(end.y, closeTo(r.points.last.y, _eps), reason: '$c');
      // A small step forward moves you at most that far (stairs excepted).
      var prev = start;
      for (var m = 1.0; m <= r.length; m += 1.0) {
        final p = r.pointAt(m);
        if (p.floor == prev.floor) {
          expect(RoutePlan.distance(prev, p), lessThanOrEqualTo(1.0 + 1e-6),
              reason: '$c at $m m');
        }
        prev = p;
      }
    }
  });
}
