import 'dart:async';

import 'geo.dart';

/// Where the device is facing, degrees clockwise from north.
///
/// Browsers have no compass, so [SimulatedHeadingSource] is driven by an
/// on-screen control. A phone build could implement this with a sensor plugin.
abstract class HeadingSource {
  double get current;
  Stream<double> get headings;

  /// True when the user sets the heading by hand.
  bool get isSimulated;
  void setHeading(double degrees);
  void dispose();
}

class SimulatedHeadingSource implements HeadingSource {
  SimulatedHeadingSource({double initial = 0})
      : _current = Geo.normalizeDeg(initial);

  final _controller = StreamController<double>.broadcast();
  double _current;

  @override
  double get current => _current;

  @override
  Stream<double> get headings => _controller.stream;

  @override
  bool get isSimulated => true;

  @override
  void setHeading(double degrees) {
    _current = Geo.normalizeDeg(degrees);
    if (!_controller.isClosed) _controller.add(_current);
  }

  void rotateBy(double degrees) => setHeading(_current + degrees);

  @override
  void dispose() => _controller.close();
}
