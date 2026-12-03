import 'dart:math' as math;

import '../models/geo_point.dart';

/// Geographic helpers. Bearings are degrees clockwise from true north.
class Geo {
  static const earthRadiusMeters = 6371008.8;

  static double _rad(double deg) => deg * math.pi / 180;
  static double _deg(double rad) => rad * 180 / math.pi;

  /// Great-circle distance in meters (haversine).
  static double distanceMeters(GeoPoint a, GeoPoint b) {
    final dLat = _rad(b.lat - a.lat);
    final dLng = _rad(b.lng - a.lng);
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(a.lat)) *
            math.cos(_rad(b.lat)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadiusMeters * math.asin(math.min(1, math.sqrt(h)));
  }

  /// Initial bearing from [a] to [b], in the range [0, 360).
  static double bearingDeg(GeoPoint a, GeoPoint b) {
    final lat1 = _rad(a.lat);
    final lat2 = _rad(b.lat);
    final dLng = _rad(b.lng - a.lng);
    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    return normalizeDeg(_deg(math.atan2(y, x)));
  }

  /// Wraps any angle into [0, 360).
  static double normalizeDeg(double deg) {
    final r = deg % 360;
    return r < 0 ? r + 360 : r;
  }

  /// Eight-point compass label, e.g. 100 -> "E".
  static String cardinal(double deg) {
    const labels = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return labels[((normalizeDeg(deg) + 22.5) ~/ 45) % 8];
  }

  /// Human-readable distance: "8 m", "120 m", "1.4 km".
  static String formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  /// Smallest signed difference `to - from`, in (-180, 180].
  static double signedDeltaDeg(double from, double to) {
    var d = normalizeDeg(to - from);
    if (d > 180) d -= 360;
    return d;
  }

  /// Moves [p] by meters north and east (flat-earth approximation, fine for
  /// venue-sized distances).
  static GeoPoint offset(GeoPoint p, {double north = 0, double east = 0}) {
    final dLat = north / earthRadiusMeters;
    final dLng = east / (earthRadiusMeters * math.cos(_rad(p.lat)));
    return GeoPoint(p.lat + _deg(dLat), p.lng + _deg(dLng));
  }

  /// Local east/north meters of [p] relative to [origin].
  static ({double east, double north}) toLocal(GeoPoint origin, GeoPoint p) {
    final north = _rad(p.lat - origin.lat) * earthRadiusMeters;
    final east = _rad(p.lng - origin.lng) *
        earthRadiusMeters *
        math.cos(_rad(origin.lat));
    return (east: east, north: north);
  }

  /// Point [meters] from [from] toward [to]. Stops at [to] if closer.
  static GeoPoint moveToward(GeoPoint from, GeoPoint to, double meters) {
    final d = distanceMeters(from, to);
    if (d <= meters || d == 0) return to;
    final local = toLocal(from, to);
    final f = meters / d;
    return offset(from, north: local.north * f, east: local.east * f);
  }
}
