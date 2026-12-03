/// Which in-app alerts the user wants.
class AlertSettings {
  const AlertSettings({
    this.nearbyRadius = 10,
    this.leftVenue = true,
    this.meetingArrival = true,
  });

  /// Choices offered in the UI. Null means nearby alerts are off.
  static const radiusOptions = <double?>[null, 10, 25, 50];

  /// Alert when a friend comes within this many meters. Null is off.
  final double? nearbyRadius;

  /// Alert when a friend leaves the venue or comes back.
  final bool leftVenue;

  /// Alert when a friend reaches the meeting point.
  final bool meetingArrival;

  static const _keep = Object();

  AlertSettings copyWith({
    Object? nearbyRadius = _keep,
    bool? leftVenue,
    bool? meetingArrival,
  }) {
    return AlertSettings(
      nearbyRadius: identical(nearbyRadius, _keep)
          ? this.nearbyRadius
          : nearbyRadius as double?,
      leftVenue: leftVenue ?? this.leftVenue,
      meetingArrival: meetingArrival ?? this.meetingArrival,
    );
  }

  Map<String, Object?> toJson() => {
        'nearbyRadius': nearbyRadius,
        'leftVenue': leftVenue,
        'meetingArrival': meetingArrival,
      };

  factory AlertSettings.fromJson(Map<String, Object?> json) {
    final r = json['nearbyRadius'];
    return AlertSettings(
      nearbyRadius: r is num ? r.toDouble() : null,
      leftVenue: json['leftVenue'] as bool? ?? true,
      meetingArrival: json['meetingArrival'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AlertSettings &&
      other.nearbyRadius == nearbyRadius &&
      other.leftVenue == leftVenue &&
      other.meetingArrival == meetingArrival;

  @override
  int get hashCode => Object.hash(nearbyRadius, leftVenue, meetingArrival);
}
