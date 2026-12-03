import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/geo_point.dart';
import '../models/venue.dart';
import 'geo.dart';

/// Converts app coordinates to the types flutter_map uses.
class MapGeometry {
  static LatLng latLng(GeoPoint p) => LatLng(p.lat, p.lng);

  /// A venue-local point (meters east [x] and north [y] of the venue center).
  static LatLng venuePoint(Venue venue, double x, double y) =>
      latLng(Geo.offset(venue.origin, north: y, east: x));

  static LatLngBounds venueBounds(Venue venue) => LatLngBounds(
        venuePoint(venue, -venue.halfWidth, -venue.halfHeight),
        venuePoint(venue, venue.halfWidth, venue.halfHeight),
      );

  static List<LatLng> venueOutline(Venue venue) => [
        venuePoint(venue, -venue.halfWidth, venue.halfHeight),
        venuePoint(venue, venue.halfWidth, venue.halfHeight),
        venuePoint(venue, venue.halfWidth, -venue.halfHeight),
        venuePoint(venue, -venue.halfWidth, -venue.halfHeight),
      ];

  static List<LatLng> zoneOutline(Venue venue, Zone z) => [
        venuePoint(venue, z.left, z.top),
        venuePoint(venue, z.right, z.top),
        venuePoint(venue, z.right, z.bottom),
        venuePoint(venue, z.left, z.bottom),
      ];
}
