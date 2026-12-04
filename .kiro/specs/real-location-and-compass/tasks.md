# Implementation plan: Real location and compass

- [ ] 1. Pure building blocks
  - [ ] 1.1 Add `HeadingSmoother` (circular low-pass filter) in `lib/services/heading_smoother.dart`
    - _Requirements: 3.2, 3.3_
  - [ ] 1.2 Property tests for the smoother: heading range, shortest turn, stillness (design properties 1-3)
    - _Requirements: 3.2, 3.3_
  - [ ] 1.3 Add `FixFilter` (use / weak / off-venue) with the 30 m, 20 s and 200 m thresholds
    - _Requirements: 2.1, 2.2, 2.5_
  - [ ] 1.4 Property test: weak fixes never move the user (design property 6)
    - _Requirements: 2.2_
  - [ ] 1.5 Add `UpdateThrottle` (2 s, trailing edge, paused = nothing sent) and its property test (design property 5)
    - _Requirements: 2.3, 2.4_
  - [ ] 1.6 Add `MapGeometry.toVenueLocal` (lat/lng → venue-local, inverse of `venuePoint`) and a round-trip property test (design property 4)
    - _Requirements: 2.1_

- [ ] 2. Location source
  - [ ] 2.1 Add `LocationSource` interface and `LocationFix` model
    - _Requirements: 2.1_
  - [ ] 2.2 Move today's Walk / tap-the-map behaviour into `SimulatedLocationSource` (no visible change; existing tests must pass)
    - _Requirements: 4.1, 4.3_
  - [ ] 2.3 Add `LiveLocationSource` using `geolocator` (foreground only); Android manifest permissions
    - _Requirements: 1.1, 1.4, 2.1_
  - [ ] 2.4 Permission flow: explanation, request on first finder tab, "open settings" when permanently denied
    - _Requirements: 1.1, 1.2, 1.3_

- [ ] 3. Compass
  - [ ] 3.1 Add `LiveHeadingSource` implementing `HeadingSource` through `HeadingSmoother`
    - _Requirements: 3.1, 3.2_
  - [ ] 3.2 Low-accuracy calibration hint in the heading row
    - _Requirements: 3.4_

- [ ] 4. Wiring
  - [ ] 4.1 Add `SourceSelector` (DEMO_SEED, web, permission, sensor availability) and use it in `main.dart`
    - _Requirements: 3.5, 4.1, 4.3_
  - [ ] 4.2 Feed `AppState` from the selected sources; send updates through `UpdateThrottle`
    - _Requirements: 2.3, 2.4_
  - [ ] 4.3 Heading row labels: "live", "simulated", "Location off · simulated", "Weak GPS ±N m"
    - _Requirements: 1.2, 2.2, 4.2_
  - [ ] 4.4 Off-venue message and route to the entrance
    - _Requirements: 2.5_

- [ ] 5. Verification
  - [ ] 5.1 Widget tests for the labels and switching; full suite and `flutter analyze` clean
    - _Requirements: all_
  - [ ] 5.2 Manual test on a real Android phone (outdoors, indoors, permission denied) and the emulator with mock locations
    - _Requirements: all_
