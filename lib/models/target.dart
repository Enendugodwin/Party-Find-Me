import 'geo_point.dart';

enum TargetKind { friend, meetingPoint }

/// What the five finding modes are guiding you to: a friend or the meeting
/// point.
class Target {
  const Target({
    required this.kind,
    required this.id,
    required this.name,
    required this.position,
    required this.floor,
  });

  /// Id used for the meeting point, which has no friend id.
  static const meetingId = 'meeting';

  final TargetKind kind;
  final String id;
  final String name;
  final GeoPoint position;
  final int floor;

  bool get isMeetingPoint => kind == TargetKind.meetingPoint;
}
