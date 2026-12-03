/// A point on the venue's walkable network, in venue-local meters
/// (x east, y north, origin at the venue center).
class WalkNode {
  const WalkNode(this.id, this.x, this.y, this.floor, {this.label});

  final String id;
  final double x;
  final double y;
  final int floor;

  /// Landmark name used in directions, e.g. "Dance floor".
  final String? label;
}

/// A walkable connection between two nodes, usable in both directions.
class WalkEdge {
  const WalkEdge(this.a, this.b, {this.stairs = false, this.cost});

  final String a;
  final String b;

  /// True for stairs between floors.
  final bool stairs;

  /// Walking cost in meters. Defaults to the straight distance; stairs
  /// should set this, since their ends share x and y.
  final double? cost;
}
