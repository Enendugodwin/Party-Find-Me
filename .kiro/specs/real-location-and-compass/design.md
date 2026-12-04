# Design: Real location and compass

## Overview
Add a `LocationSource` interface next to the existing `HeadingSource`, give
each a live (device) and a simulated implementation, and let a small
`SourceSelector` choose between them. `AppState` already owns the user's
position and heading; it switches from "set by the controls" to "fed by a
source". Screens don't change.

```
 Geolocator ──► LiveLocationSource ─┐
                                    ├─► SourceSelector ──► AppState ──► screens
 Simulated controls ──► SimulatedLocationSource ┘             │
                                                              └──► FriendRepository.updateMyLocation (throttled)
 Compass ──► HeadingSmoother ──► LiveHeadingSource ─┐
                                                    ├─► AppState.heading
 Turn arrows / slider ──► SimulatedHeadingSource ───┘
```

## Components

### `LocationSource` (new, `lib/services/location_source.dart`)
```dart
abstract class LocationSource {
  Stream<LocationFix> get fixes;
  bool get isSimulated;
  Future<LocationPermissionState> ensurePermission(); // asks only when needed
  void dispose();
}
class LocationFix { final GeoPoint point; final double accuracyM; final DateTime at; }
```
- `LiveLocationSource`: wraps the `geolocator` package (foreground only,
  `distanceFilter` 2 m, high accuracy).
- `SimulatedLocationSource`: emits whatever the existing Walk / tap-the-map
  controls set. This is today's behaviour, moved behind the interface.

### `LiveHeadingSource` (implements existing `HeadingSource`)
- Reads the magnetometer heading (candidate package: `flutter_compass`;
  confirm maintenance on pub.dev before adding).
- Passes readings through `HeadingSmoother`.

### `HeadingSmoother` (pure, `lib/services/heading_smoother.dart`)
Low-pass filter on the unit circle so wrap-around at north is handled:

$$
\hat{\theta}_{t} = \operatorname{atan2}\!\big((1-\alpha)\sin\hat{\theta}_{t-1} + \alpha\sin\theta_t,\;
(1-\alpha)\cos\hat{\theta}_{t-1} + \alpha\cos\theta_t\big)
$$

with $\alpha \approx 0.2$, normalised to $[0, 360)$.

### `FixFilter` (pure, `lib/services/fix_filter.dart`)
Decides whether a fix is used, held (weak), or marks the user off-venue, using
the thresholds in Requirement 2 (30 m accuracy, 20 s staleness, 200 m outside).

### `UpdateThrottle` (pure)
Lets at most one `updateMyLocation` call through every 2 s, and always sends
the latest position (trailing edge). Never sends while sharing is paused.

### `SourceSelector`
Chooses live or simulated sources: simulated if `DEMO_SEED` is set, on web, if
permission is denied, or if no sensor exists. Switching keeps the last position
and heading.

## Data flow for one fix
1. `LiveLocationSource` emits `LocationFix`.
2. `FixFilter` classifies it (use / weak / off-venue).
3. A new `MapGeometry.toVenueLocal` (the inverse of the existing
   `MapGeometry.venuePoint` / `Geo.offset`) converts lat/lng to venue-local
   meters; floor comes from the UI.
4. `AppState` updates position and notifies listeners, then routes and the radar
   recompute as they do today.
5. `UpdateThrottle` forwards to `FriendRepository.updateMyLocation`.

## Correctness properties (property-based tests)
1. **Heading range:** for any input sequence, every smoothed heading is in $[0, 360)$.
2. **Shortest turn:** for headings $a$, $b$, one smoothing step moves the
   estimate by at most $|\Delta(a,b)| \le 180°$ in the direction of the shorter arc.
3. **Stillness:** for a constant input $\theta$, the smoothed heading converges to $\theta$.
4. **Round trip:** for any point inside the venue, local → lat/lng → local
   returns the same point within 0.01 m.
5. **Throttle:** for any sequence of updates, the calls sent are at least 2 s
   apart, the last update is always eventually sent, and nothing is sent while paused.
6. **Fix filter:** a fix with accuracy > 30 m never changes the user's position.

## Error handling
- Permission denied → simulated source + "Location off · simulated".
- Location services off → prompt to turn them on; keep simulated meanwhile.
- Sensor stream error → log, switch to simulated, keep last values.

## Testing strategy
- Pure parts (`HeadingSmoother`, `FixFilter`, `UpdateThrottle`, geometry):
  property-based tests in the style of `test/venue_router_property_test.dart`
  (seeded random cases, failing seed in the reason).
- `AppState` + fake sources: unit tests for switching and paused sharing.
- Widget tests: heading-row labels ("live", "simulated", "Weak GPS").
- Manual: real phone outdoors and indoors; emulator with mock locations.
