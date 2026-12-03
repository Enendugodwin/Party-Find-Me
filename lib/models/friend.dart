import 'geo_point.dart';

enum FriendStatus { online, away }

class Friend {
  const Friend({
    required this.id,
    required this.name,
    required this.position,
    required this.floor,
    required this.status,
    required this.lastSeen,
  });

  final String id;
  final String name;
  final GeoPoint position;

  /// Venue floor index, 0 = ground.
  final int floor;
  final FriendStatus status;
  final DateTime lastSeen;

  Friend copyWith({
    GeoPoint? position,
    int? floor,
    FriendStatus? status,
    DateTime? lastSeen,
  }) {
    return Friend(
      id: id,
      name: name,
      position: position ?? this.position,
      floor: floor ?? this.floor,
      status: status ?? this.status,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}
