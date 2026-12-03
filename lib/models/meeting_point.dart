import 'geo_point.dart';

/// A spot the whole group can head to. Shared with every member.
class MeetingPoint {
  const MeetingPoint({
    required this.position,
    required this.floor,
    required this.label,
    required this.setBy,
    this.poiId,
  });

  final GeoPoint position;
  final int floor;

  /// Short description, e.g. "Main bar" or "Near Entrance".
  final String label;

  /// Name of the member who set it.
  final String setBy;

  /// Set when the meeting point is a named place in the venue.
  final String? poiId;
}
