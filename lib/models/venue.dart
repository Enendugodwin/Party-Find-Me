import 'geo_point.dart';
import 'walkway.dart';

enum PoiKind { stage, bar, entrance, restroom, lounge, other }

/// A point of interest, positioned in venue-local meters (x east, y north,
/// origin at the venue center).
class Poi {
  const Poi({
    required this.id,
    required this.name,
    required this.kind,
    required this.floor,
    required this.x,
    required this.y,
  });

  final String id;
  final String name;
  final PoiKind kind;
  final int floor;
  final double x;
  final double y;
}

/// A rectangular area drawn on the floor plan, in venue-local meters.
class Zone {
  const Zone({
    required this.name,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.kind,
  });

  final String name;
  final double left;
  final double top;
  final double right;
  final double bottom;
  final PoiKind kind;
}

class VenueFloor {
  const VenueFloor({required this.name, required this.zones});

  final String name;
  final List<Zone> zones;
}

class Venue {
  const Venue({
    required this.name,
    required this.origin,
    required this.halfWidth,
    required this.halfHeight,
    required this.floors,
    required this.pois,
    this.walkNodes = const [],
    this.walkEdges = const [],
    this.entranceNodeId,
  });

  final String name;

  /// Geographic location of the venue center.
  final GeoPoint origin;

  /// Half the venue size in meters, east-west and north-south.
  final double halfWidth;
  final double halfHeight;
  final List<VenueFloor> floors;
  final List<Poi> pois;

  /// Walkable network for indoor routes (corridors, doorways, stairs).
  final List<WalkNode> walkNodes;
  final List<WalkEdge> walkEdges;

  /// The node routes use to leave the building.
  final String? entranceNodeId;

  List<Poi> poisOnFloor(int floor) =>
      pois.where((p) => p.floor == floor).toList();

  Poi? poiById(String? id) {
    for (final p in pois) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Names the spot at venue-local ([x], [y]) on [floor]: the zone it is in,
  /// or else the nearest place on that floor.
  ({String name, bool inZone}) describe(double x, double y, int floor) {
    if (floor >= 0 && floor < floors.length) {
      for (final z in floors[floor].zones) {
        final inX = x >= z.left && x <= z.right;
        final inY = y <= z.top && y >= z.bottom;
        if (inX && inY) return (name: z.name, inZone: true);
      }
    }
    Poi? best;
    var bestD = double.infinity;
    for (final p in poisOnFloor(floor)) {
      final d = (p.x - x) * (p.x - x) + (p.y - y) * (p.y - y);
      if (d < bestD) {
        bestD = d;
        best = p;
      }
    }
    return (name: best?.name ?? name, inZone: false);
  }

  /// Short label for a spot, e.g. "Dance floor" or "Near Entrance".
  String labelFor(double x, double y, int floor) {
    final d = describe(x, y, floor);
    return d.inZone ? d.name : 'Near ${d.name}';
  }

  /// True when venue-local ([x], [y]) is inside the building.
  bool containsLocal(double x, double y) =>
      x.abs() <= halfWidth && y.abs() <= halfHeight;

  String floorName(int floor) =>
      floor >= 0 && floor < floors.length ? floors[floor].name : 'Floor $floor';
}
