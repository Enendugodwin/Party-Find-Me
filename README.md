# Party, Find Me (Flutter)

Find your friends in a crowd. You join a group, pick a friend, and find them with three linked modes: Map, Radar and Find.

This build runs in Chrome with **simulated data**. Friends walk around a sample venue ("The Warehouse"). A browser has no compass or GPS, so you set the way you're facing with an on-screen control.

## Run it

The Flutter SDK is at `C:\src\flutter` and isn't on PATH, so use the full path.

**Fast (optimized build), for trying the app:**

```powershell
cd C:\Users\user\kiroapp\party_find_me_flutter
powershell -ExecutionPolicy Bypass -File tool\run_release.ps1
```

This builds the release version and serves it at http://localhost:5055 with gzip. Add `-SkipBuild` to serve the last build again. The server (`tool/serve_release.dart`) uses only the Dart SDK and listens on localhost only.

| | Debug (`flutter run`) | Release (`run_release.ps1`) |
|---|---|---|
| Download | Runtime file alone is 16.5 MB | About 3 MB total (app 884 KB, engine 2 MB) |
| Load time (measured locally) | 12.5 s for the runtime file alone | About 0.3 s once the server is warm |
| Speed in the browser | Unoptimized, with debug checks | Optimized and minified |

**Slow (debug), for changing code with hot reload:**

```powershell
C:\src\flutter\bin\flutter.bat run -d chrome --web-port 5055
```

In that terminal, `r` hot-reloads and `q` quits.

Other commands:

```powershell
C:\src\flutter\bin\flutter.bat analyze     # static checks
C:\src\flutter\bin\flutter.bat test        # 107 tests
C:\src\flutter\bin\flutter.bat build web   # release build in build\web
```

## Try it

1. Enter your name.
2. Create a group, which shows a 6-character code, or join one with the demo code **PARTY1**.
3. Tap a friend. Every mode now targets that friend.
4. Use the bar above the tabs to turn left/right or drag the slider. This sets the simulated compass heading.
5. Move yourself by tapping the map on the Map tab, or use the **Walk** buttons. The Find tab shows "found" once you are under 5 m.

On the maps, drag to pan. Zoom with the +/− buttons, pinch or double-click. The mouse wheel scrolls the page, not the map. The target button shows the whole venue again.

| Mode | What it does |
|---|---|
| Radar | All friends placed by bearing and distance, heading-up. Tap a dot to target that friend. |
| Map | Route and venue together, like a sat-nav. The summary at the top shows walking distance, ETA at 1.1 m/s, progress and the next turn ("Head east, then: Turn left at Dance floor entrance in 15 m"). Below it is an OpenStreetMap view of the venue with a route drawn along its walkways, up the stairs if needed, and out through the Entrance if a friend stepped outside (dashed). A **Directions** list shows every step. Switch floors, tap a friend pin to target them, tap empty map to move yourself, and set the meeting point. |
| Find | Direction and proximity together. An arrow points at the target relative to where you face, with a turn hint. It sits inside rings that fill in as you get closer, with a warmer/colder hint, signal bars, and a "found" check mark under 5 m. |

All three modes work for a friend or for the meeting point.

## Group features

| Feature | Where | What it does |
|---|---|---|
| Meeting point | Map tab | Tap a place in the list, or press **Drop meeting point** and tap the map. Everyone in the group sees the flag, and simulated friends walk to it. It appears as a card on the friend list, a square on the radar, and a target for every mode. |
| Quick messages | Speech-bubble button in the finder, or the messages button on the friend list | One tap sends "Where are you?", "On my way", "Meet at the meeting point", "Stay where you are" or "I found you!" to a friend or everyone. Simulated friends reply after about 1.5 s. "Where are you?" gets the zone they're in, and "Stay where you are" makes them stop. Unread replies show a badge and a pop-up. |
| Pause sharing | Top of the friend list, and the group page | Hide your location for 15 minutes, 1 hour, or until you turn it back on. It resumes by itself when the time is up. While it's paused the app stops sending your position, and your map pin shows "You (hidden)". |
| Remember me | Automatic | A reload keeps your name, group, pause and alert settings. They're stored in the browser's localStorage under `party_find_me.session.v1`. **Sign out** clears them. |
| Nearby alerts | Group page, under Alerts | Pop-ups when a friend comes within 10, 25 or 50 m (or off), leaves or returns to the venue, or reaches the meeting point. Friends already close when you join don't trigger one. Simulated friends occasionally step outside and come back. |
| Group page | Group button on the friend list | Group code, copy code, copy invite link, your sharing status, alert settings and members. The organiser can remove people. **Leave group** is here too. |

Invite links look like `http://localhost:5055/?join=ABC234`. Opening one fills in the code after you enter your name.

These features are simulated as well. Messages and the meeting point live in memory, so they disappear on a reload. Your name, group and settings are kept.

The original static concept board is still available from "View design concepts" on the welcome screen.

## Maps

The Map tab uses [flutter_map](https://pub.dev/packages/flutter_map) with OpenStreetMap tiles from `tile.openstreetmap.org`. It needs no API key. The sample venue sits near London Bridge, so you'll see real streets there. Zones, places and people are drawn on top.

- The map shows an "© OpenStreetMap contributors" credit, which OSM requires.
- The public tile server is fine for development. For real traffic, OSM's [tile usage policy](https://operations.osmfoundation.org/policies/tiles/) asks you to use a tile provider or your own server. To switch, change `OsmMap.tileUrl` in `lib/widgets/osm_map.dart`.
- Tests pass `showMapTiles: false` to `PartyFindMeApp`, because widget tests have no network.

### Indoor routes

OpenStreetMap and Google Maps only route along streets. Neither knows the inside of a venue, so the app routes along a **walkway network** that belongs to the venue: corridors, doorways, open floor and stairs (`walkNodes` and `walkEdges` on `Venue`). The route finder is `lib/services/venue_router.dart`:

- It joins you and the target to the nearest walkway and finds the shortest path (Dijkstra).
- It writes directions, naming turns after landmarks such as "Turn left at Dance floor entrance".
- Within 8 m on the same floor, it goes straight there.
- For a friend outside the building, the route goes to the Entrance and then outside.
- **Walk** buttons follow the route, so walking up the stairs puts you on the Mezzanine.
- The Find tab won't say "found" while your friend is on a different floor.

The sample venue's walkways are made up. A real venue needs its own walkway data from the backend, for example drawn once per venue in an editor. Simulated friends still wander freely rather than along walkways, and the Find arrow points straight at them like a compass.

## Code layout

```
lib/
  main.dart                 App root, dependency injection, session flow
  models/                   Friend, Group, Venue, GeoPoint, MeetingPoint, ChatMessage,
                            AlertSettings, AppNotice, Target
  services/
    friend_repository.dart  Data interface (the backend swap point)
    simulated_friend_repository.dart
    session_store.dart      Saves the session (localStorage on web)
    heading_source.dart     Compass interface + simulated version
    geo.dart                Distance, bearing, local offsets
    map_geometry.dart       Venue coordinates to map coordinates
    route_math.dart         ETA and progress
    proximity.dart          Signal strength, warmer/colder, arrival
  state/                    AppState (ChangeNotifier) and AppScope
  painters/                 Custom-drawn radar, arrow, route, proximity rings, tab icons
  screens/                  Welcome, group, friend list, messages, group page,
                            shell and the five modes
  theme/, widgets/          Maps, sharing controls, quick-message sheet, alert pop-ups
test/                       Unit, widget and end-to-end tests
```

## Connecting the real backend

All data goes through `FriendRepository` in `lib/services/friend_repository.dart`. To use the Node API on port 3001:

1. Write `HttpFriendRepository implements FriendRepository`, mapping each method to the API:
   - groups: `createGroup`, `joinGroup`, `restoreGroup`
   - venue: `loadVenue`
   - live data: `watchFriends`, `watchMeetingPoint`, `watchMessages` (poll, or use a WebSocket)
   - actions: `setMeetingPoint`, `sendMessage`, `removeMember`, `setSharing`, `updateMyLocation`

   The server should enforce that only the organiser can remove members, and should limit join attempts.
2. Pass it in `main.dart`: `runApp(PartyFindMeApp(repository: HttpFriendRepository(...)))`.

No screen code changes. A real compass works the same way through `HeadingSource`.

Not done yet: there's no HTTP repository and no real GPS or compass. Messages and the meeting point don't survive a reload in the simulation. Walkway data exists only for the sample venue, and alerts only show inside the open app (no browser or phone notifications).

## Built with Kiro

This project was built with [Kiro](https://kiro.dev). The `.kiro/` folder contains:

- `.kiro/steering/`: product, tech and structure guidance that Kiro follows on every request.
- `.kiro/hooks/`: `analyze-on-save` runs `flutter analyze` when a Dart file is saved; `test-after-task` runs the full test suite after each spec task.
- `.kiro/specs/real-location-and-compass/`: requirements, design and task plan for the next feature (device GPS and compass).

Property-based tests for the indoor router are in `test/venue_router_property_test.dart`.

## License

[MIT](LICENSE)
