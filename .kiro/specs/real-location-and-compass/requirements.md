# Requirements: Real location and compass

## Introduction
Today the app simulates your position ("Walk 3 m", tap the map) and your
heading (turn arrows / slider). This feature uses the phone's GPS and compass
when they're available and good enough, and falls back to the current
simulated controls when they aren't (web, emulator, indoors with no fix,
permission denied). Screens keep using the existing `HeadingSource` and
`AppState` APIs, so no screen should need to know which source is active.

## Glossary
- **Fix**: a position reading from the device, with an accuracy radius in meters.
- **Venue-local**: meters east (x) and north (y) of the venue centre.
- **Live source / simulated source**: device sensors vs. the on-screen controls.

## Requirement 1: Location permission
**User story:** As a user, I want to be asked for location access only when I
need it, so that I understand why the app wants it.

**Acceptance criteria**
1. WHEN the user opens a finder tab (Map, Radar or Find) for the first time THE
   SYSTEM SHALL explain why location is needed and then request
   "while using the app" permission.
2. IF permission is denied THEN THE SYSTEM SHALL keep working with the simulated
   position and show "Location off · simulated" in the heading row.
3. IF permission is permanently denied THEN THE SYSTEM SHALL offer a button that
   opens the system settings for the app.
4. THE SYSTEM SHALL NOT request background location.

## Requirement 2: Using GPS fixes
**User story:** As a user, I want my dot to follow me, so that distances and
routes are real.

**Acceptance criteria**
1. WHEN a fix arrives with accuracy of 30 m or better THE SYSTEM SHALL convert it to
   venue-local coordinates and use it as the user's position.
2. WHEN a fix is worse than 30 m, or no fix has arrived for 20 s, THE SYSTEM SHALL
   keep the last good position and show "Weak GPS" with the accuracy.
3. WHILE location sharing is paused THE SYSTEM SHALL NOT call
   `FriendRepository.updateMyLocation`.
4. THE SYSTEM SHALL send at most one location update per 2 s to the repository.
5. WHEN the fix is more than 200 m outside the venue THE SYSTEM SHALL show
   "You're not at the venue" and route to the entrance (existing outdoor leg).
6. THE SYSTEM SHALL keep the user's floor as chosen in the floor switcher,
   because GPS can't tell floors apart.

## Requirement 3: Using the compass
**User story:** As a user, I want the radar and Find arrow to turn with me, so
that "straight ahead" means straight ahead.

**Acceptance criteria**
1. WHERE the device has a compass THE SYSTEM SHALL provide headings from it
   through `HeadingSource`, with `isSimulated == false`.
2. THE SYSTEM SHALL smooth headings so that the displayed heading does not jitter
   by more than 5° while the phone is held still.
3. WHEN the heading crosses north (e.g. 359° to 1°) THE SYSTEM SHALL turn the
   short way (2°), never 358° the other way.
4. IF the compass reports low accuracy THEN THE SYSTEM SHALL show "Calibrate
   compass: move your phone in a figure 8".
5. WHERE no compass exists (web, emulator) THE SYSTEM SHALL use the existing
   simulated heading control unchanged.

## Requirement 4: Switching between live and simulated
**User story:** As a demo presenter, I want to force simulation, so that demos
behave the same everywhere.

**Acceptance criteria**
1. WHEN the app is built with `DEMO_SEED` THE SYSTEM SHALL use simulated sources only.
2. THE SYSTEM SHALL label the heading row "live" or "simulated" to match the active source.
3. WHEN the live source becomes unavailable THE SYSTEM SHALL switch to the
   simulated source at the last known position and heading without a jump.
