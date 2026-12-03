/// Route progress and arrival estimates.
class RouteMath {
  /// Walking pace through a crowd, meters per second.
  static const crowdWalkingSpeed = 1.1;

  static const segments = 8;

  static double etaSeconds(double distanceMeters,
          {double speed = crowdWalkingSpeed}) =>
      distanceMeters <= 0 ? 0 : distanceMeters / speed;

  static String formatEta(double seconds) {
    if (seconds < 1) return 'Here';
    if (seconds < 60) return 'Under 1 min';
    return '${(seconds / 60).round()} min';
  }

  /// Share of the route covered since it started, 0..1.
  static double progress({required double start, required double current}) {
    if (start <= 0) return 1;
    return (1 - current / start).clamp(0.0, 1.0);
  }

  static int filledSegments(double progress) =>
      // The epsilon keeps 0.4999999 (rounding along a route) at half full.
      (progress.clamp(0.0, 1.0) * segments + 1e-9).floor();
}
