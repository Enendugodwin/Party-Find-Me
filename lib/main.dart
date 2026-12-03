// Flutter 3.47+ marks package:flutter/material.dart as deprecated in favour of
// package:material_ui. The import is kept to avoid another dependency.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: deprecated_member_use
import 'package:flutter/services.dart';

import 'screens/friend_list_screen.dart';
import 'screens/group_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/friend_repository.dart';
import 'services/heading_source.dart';
import 'services/session_store.dart';
import 'services/simulated_friend_repository.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/notice_listener.dart';
import 'widgets/osm_map.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The finder screens are built for a phone held upright. (No effect on web.)
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const PartyFindMeApp());
}

/// Fixed simulation seed for repeatable demo recordings, e.g.
/// `flutter build apk --dart-define=DEMO_SEED=7`. Zero (the default) keeps
/// the simulation random. Demo builds also keep everyone inside the venue,
/// so a friend doesn't wander outside mid-recording.
const _demoSeed = int.fromEnvironment('DEMO_SEED');

class PartyFindMeApp extends StatefulWidget {
  const PartyFindMeApp({
    super.key,
    this.repository,
    this.headingSource,
    this.sessionStore,
    this.initialUri,
    this.showMapTiles = true,
  });

  /// Swap in an HTTP-backed repository here to use the real backend.
  final FriendRepository? repository;
  final HeadingSource? headingSource;

  /// Where the session is saved between reloads. Defaults to device storage.
  final SessionStore? sessionStore;

  /// Page address, read for `?join=CODE` invite links. Defaults to [Uri.base].
  final Uri? initialUri;

  /// Download OpenStreetMap tiles. Tests turn this off (no network).
  final bool showMapTiles;

  @override
  State<PartyFindMeApp> createState() => _PartyFindMeAppState();
}

class _PartyFindMeAppState extends State<PartyFindMeApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  late final AppState _state = AppState(
    repository: widget.repository ??
        (_demoSeed == 0
            ? SimulatedFriendRepository()
            : SimulatedFriendRepository(seed: _demoSeed, leaveChance: 0)),
    headingSource: widget.headingSource ?? SimulatedHeadingSource(),
    store: widget.sessionStore ?? PrefsSessionStore(),
    inviteCode: (widget.initialUri ?? Uri.base).queryParameters['join'],
    inviteBase: widget.initialUri ?? Uri.base,
  );

  @override
  void initState() {
    super.initState();
    _state.restore();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MapTiles(
        enabled: widget.showMapTiles,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Party, Find Me',
          theme: buildAppTheme(),
          scaffoldMessengerKey: _messengerKey,
          builder: (context, child) => NoticeListener(
            state: _state,
            messengerKey: _messengerKey,
            child: child!,
          ),
          home: const RootFlow(),
        ),
      ),
    );
  }
}

/// Picks the screen for the current session step.
class RootFlow extends StatelessWidget {
  const RootFlow({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.restoring) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(key: Key('restoring'))),
      );
    }
    if (state.userName == null) return const WelcomeScreen();
    if (state.group == null) return const GroupScreen();
    if (state.showNewGroupCode) return const GroupCreatedScreen();
    return const FriendListScreen();
  }
}
