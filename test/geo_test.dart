import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/models/geo_point.dart';
import 'package:party_find_me/services/geo.dart';

void main() {
  group('distance', () {
    test('one degree of latitude is about 111.2 km', () {
      final d = Geo.distanceMeters(const GeoPoint(0, 0), const GeoPoint(1, 0));
      expect(d, closeTo(111195, 5));
    });

    test('London to Paris is about 343.5 km', () {
      final d = Geo.distanceMeters(
        const GeoPoint(51.5074, -0.1278),
        const GeoPoint(48.8566, 2.3522),
      );
      expect(d / 1000, closeTo(343.5, 1.0));
    });

    test('same point is zero', () {
      expect(Geo.distanceMeters(const GeoPoint(10, 10), const GeoPoint(10, 10)),
          0);
    });
  });

  group('bearing', () {
    const o = GeoPoint(0, 0);
    test('cardinal directions', () {
      expect(Geo.bearingDeg(o, const GeoPoint(1, 0)), closeTo(0, 1e-9));
      expect(Geo.bearingDeg(o, const GeoPoint(0, 1)), closeTo(90, 1e-9));
      expect(Geo.bearingDeg(o, const GeoPoint(-1, 0)), closeTo(180, 1e-9));
      expect(Geo.bearingDeg(o, const GeoPoint(0, -1)), closeTo(270, 1e-9));
    });

    test('London to Paris is about 148 degrees', () {
      final b = Geo.bearingDeg(
        const GeoPoint(51.5074, -0.1278),
        const GeoPoint(48.8566, 2.3522),
      );
      expect(b, closeTo(148.1, 0.5));
    });
  });

  group('angles', () {
    test('normalize wraps into [0, 360)', () {
      expect(Geo.normalizeDeg(-90), 270);
      expect(Geo.normalizeDeg(720), 0);
    });

    test('signed delta takes the short way round', () {
      expect(Geo.signedDeltaDeg(350, 10), 20);
      expect(Geo.signedDeltaDeg(10, 350), -20);
      expect(Geo.signedDeltaDeg(0, 180), 180);
    });

    test('cardinal labels and distance formatting', () {
      expect(Geo.cardinal(0), 'N');
      expect(Geo.cardinal(100), 'E');
      expect(Geo.cardinal(350), 'N');
      expect(Geo.cardinal(225), 'SW');
      expect(Geo.formatDistance(7.6), '8 m');
      expect(Geo.formatDistance(1430), '1.4 km');
    });
  });

  group('local offsets', () {
    const origin = GeoPoint(51.5, -0.08);
    test('offset then toLocal round-trips', () {
      final p = Geo.offset(origin, north: 30, east: -40);
      final l = Geo.toLocal(origin, p);
      expect(l.north, closeTo(30, 0.01));
      expect(l.east, closeTo(-40, 0.01));
      expect(Geo.distanceMeters(origin, p), closeTo(50, 0.05));
    });

    test('moveToward shortens distance and stops at the target', () {
      final target = Geo.offset(origin, north: 10);
      final mid = Geo.moveToward(origin, target, 4);
      expect(Geo.distanceMeters(mid, target), closeTo(6, 0.01));
      expect(Geo.moveToward(origin, target, 50), target);
    });
  });
}
