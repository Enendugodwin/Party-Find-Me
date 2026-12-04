---
inclusion: always
---

# Project structure

```
lib/
  main.dart            App entry: repository, heading source, session store, portrait lock
  models/              Plain immutable data: Friend, Group, Venue, Walkway, RoutePlan, MeetingPoint...
  services/
    friend_repository.dart        The app's only data interface (groups, friends, messages, meeting point)
    simulated_friend_repository.dart  Today's implementation: simulated venue in Shoreditch + 4 friends
    heading_source.dart           Compass interface + SimulatedHeadingSource
    venue_router.dart             Dijkstra over the venue's walkway graph -> RoutePlan + directions
    geo.dart, map_geometry.dart   Distances, bearings, venue-local <-> lat/lng
    proximity.dart, route_math.dart  Find-tab rings/signal, ETA and progress
    session_store.dart            Saved session (shared_preferences / memory)
  state/               AppState (ChangeNotifier) + AppScope (InheritedNotifier)
  screens/             Welcome, Group, FriendList, Shell (Map | Radar | Find), Messages, GroupDetails
  painters/            CustomPainters for radar, venue, route, direction arrow, proximity rings
  widgets/             Shared UI: OSM map, heading control, sharing controls, quick messages
test/                  Widget, unit and property-based tests (test_helpers.dart for setup)
tool/                  Release web server and the hook check script
```

## Conventions
- Venue coordinates are **venue-local meters**: x east, y north, origin at the
  venue centre. Convert to lat/lng only at the map layer.
- Floors are integers: 0 = Ground, 1 = Mezzanine. Stairs are walkway edges
  between floors.
- Widget keys (`Key('routeTitle')`, `Key('venueHint')`...) are part of the test
  contract; keep them stable when refactoring.
- New screens go in `lib/screens/`, new data sources implement
  `FriendRepository` in `lib/services/`.
- Every new feature needs tests; pure logic should also get a property-based test.
