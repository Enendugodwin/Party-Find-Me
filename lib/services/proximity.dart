import 'dart:math' as math;

enum ProximityHint { found, warmer, colder, steady }

/// Close-range "hot and cold" logic.
class Proximity {
  /// Closer than this counts as found.
  static const arrivalMeters = 5.0;

  /// Distance change needed before the hint flips.
  static const changeMeters = 0.5;

  /// Beyond this the signal reads zero.
  static const maxSignalMeters = 60.0;

  static const bars = 5;

  /// 1 at 1 m or closer, 0 at [maxSignalMeters], log scale in between, like
  /// a radio signal.
  static double signalStrength(double meters) {
    if (meters <= 1) return 1;
    if (meters >= maxSignalMeters) return 0;
    return 1 - math.log(meters) / math.log(maxSignalMeters);
  }

  static int filledBars(double strength) =>
      (strength.clamp(0.0, 1.0) * bars).ceil();

  static String label(ProximityHint hint) => switch (hint) {
        ProximityHint.found => 'Found!',
        ProximityHint.warmer => 'Warmer',
        ProximityHint.colder => 'Colder',
        ProximityHint.steady => 'Keep looking',
      };
}

/// Tracks distance over time to say warmer or colder.
class ProximityTracker {
  double? _reference;
  ProximityHint _hint = ProximityHint.steady;

  ProximityHint get hint => _hint;

  ProximityHint update(double meters) {
    if (meters < Proximity.arrivalMeters) {
      _reference = meters;
      return _hint = ProximityHint.found;
    }
    final ref = _reference;
    if (ref == null || _hint == ProximityHint.found) {
      _reference = meters;
      return _hint = ProximityHint.steady;
    }
    final delta = ref - meters;
    if (delta.abs() <= Proximity.changeMeters) return _hint; // sticky
    _reference = meters;
    return _hint = delta > 0 ? ProximityHint.warmer : ProximityHint.colder;
  }

  void reset() {
    _reference = null;
    _hint = ProximityHint.steady;
  }
}
