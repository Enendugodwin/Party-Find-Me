---
inclusion: always
---

# Tech stack and commands

- **Flutter** (Dart SDK ^3.0, tested with Flutter 3.50.1), Material 3.
- **flutter_map 8.3** + **latlong2** for OpenStreetMap tiles. Always show the
  "© OpenStreetMap contributors" attribution.
- **shared_preferences** for "remember me" and the saved session.
- No state-management package: one `AppState` (`ChangeNotifier`) exposed through
  `AppScope` (an `InheritedNotifier`).
- Targets: Android (SDK levels from Flutter's defaults; API 36 with Flutter
  3.50, which Google Play requires) and web. App ID `com.partyfindme.party_find_me`.

## Commands
On this machine Flutter is at `C:\src\flutter\bin\flutter.bat` (not on PATH);
`tool/flutter_check.ps1` finds it automatically.

| Task | Command |
| --- | --- |
| Analyze | `flutter analyze` |
| All tests | `flutter test` |
| Property tests only | `flutter test test/venue_router_property_test.dart` |
| Android APK | `flutter build apk --release` |
| Demo APK (fixed data) | `flutter build apk --release --target-platform android-x64 --dart-define=DEMO_SEED=7` |
| Web release | `flutter build web --release` then `tool/run_release.ps1` |

## Build-time options (`--dart-define`)
- `DEMO_SEED=<int>`: fixed random seed, friends never leave. For demos and videos.
- `INVITE_BASE_URL=https://...`: web address used for invite links on Android.

## Rules
- `flutter analyze` must be clean and all tests must pass before a task is done
  (the hooks in `.kiro/hooks` run these automatically).
- Screens depend only on `FriendRepository` and `HeadingSource`; never call a
  concrete implementation from UI code.
- Prefer pure functions in `lib/services/` (geo, routing, proximity) so they can
  be covered by property-based tests.
- Keep rebuilds cheap: use `const` widgets and listen to the narrowest state.
- Don't add packages without a clear need; check pub.dev for maintenance.
