import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';

import '../models/alert_settings.dart';
import '../models/app_notice.dart';
import '../models/chat_message.dart';
import '../models/friend.dart';
import '../models/geo_point.dart';
import '../models/group.dart';
import '../models/meeting_point.dart';
import '../models/route_plan.dart';
import '../models/target.dart';
import '../models/venue.dart';
import '../services/friend_repository.dart';
import '../services/geo.dart';
import '../services/heading_source.dart';
import '../services/session_store.dart';
import '../services/venue_router.dart';

/// Everything the screens need. Screens read it through `AppScope`.
class AppState extends ChangeNotifier {
  AppState({
    required this.repository,
    required this.headingSource,
    SessionStore? store,
    DateTime Function()? clock,
    String? inviteCode,
    this.inviteBase,
  })  : store = store ?? MemorySessionStore(),
        _clock = clock ?? DateTime.now,
        _pendingJoinCode = parseInviteCode(inviteCode) {
    _heading = headingSource.current;
    _headingNotifier = ValueNotifier<double>(_heading);
    // Heading changes many times a second while turning. They go to
    // [headingChanges] only, so screens that ignore heading don't rebuild.
    _headingSub = headingSource.headings.listen((h) {
      _heading = h;
      _headingNotifier.value = h;
    });
  }

  final FriendRepository repository;
  final HeadingSource headingSource;
  final SessionStore store;
  final DateTime Function() _clock;

  /// The app's web address, used for invite links. On Android this is a
  /// file address, which nobody else can open.
  final Uri? inviteBase;

  StreamSubscription<double>? _headingSub;
  StreamSubscription<List<Friend>>? _friendsSub;
  StreamSubscription<MeetingPoint?>? _meetingSub;
  StreamSubscription<List<ChatMessage>>? _messagesSub;
  final _noticeCtl = StreamController<AppNotice>.broadcast();

  String? _userName;
  Group? _group;
  bool _codeAcknowledged = false;
  Venue? _venue;
  List<Friend> _friends = const [];
  String? _selectedFriendId;
  bool _targetMeeting = false;
  double _heading = 0;
  GeoPoint? _userPosition;
  double? _routeStartDistance;
  bool _busy = false;
  bool _restoring = false;
  String? _error;
  bool _disposed = false;
  String? _pendingJoinCode;

  MeetingPoint? _meeting;
  List<ChatMessage> _messages = const [];
  int _readCount = 0;
  bool _messagesOpen = false;
  bool _messagesPrimed = false;

  bool _sharingPaused = false;
  DateTime? _pausedUntil;
  Timer? _resumeTimer;

  AlertSettings _alerts = const AlertSettings();
  final Map<String, bool> _near = {};
  final Map<String, bool> _inVenue = {};
  final Map<String, bool> _atMeeting = {};
  bool _alertsPrimed = false;

  // ---- Session -------------------------------------------------------------

  String? get userName => _userName;
  Group? get group => _group;
  Venue? get venue => _venue;
  bool get busy => _busy;
  bool get restoring => _restoring;
  String? get error => _error;

  /// The owner sees the new code once before the friend list.
  bool get showNewGroupCode =>
      _group != null && _group!.isOwner && !_codeAcknowledged;

  static String? validateName(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return 'Enter your name so friends can find you';
    if (name.length < 2) return 'Use at least 2 characters';
    if (name.length > 20) return 'Use 20 characters or fewer';
    return null;
  }

  /// Loads the saved session, if any, and re-enters the saved group.
  Future<void> restore() async {
    _restoring = true;
    notifyListeners();
    try {
      final saved = await store.load();
      if (saved == null || _disposed) return;
      _alerts = saved.alerts;
      final name = saved.userName;
      if (name == null || validateName(name) != null) return;
      _userName = name.trim();
      if (saved.pausedIndefinitely) {
        _sharingPaused = true;
      } else if (saved.pausedUntil != null &&
          saved.pausedUntil!.isAfter(_clock())) {
        _sharingPaused = true;
        _pausedUntil = saved.pausedUntil;
        _scheduleResume();
      }
      final group = saved.group;
      if (group != null) {
        try {
          final g = await repository.restoreGroup(group, userName: _userName!);
          if (_disposed) return;
          await _enterGroup(g, acknowledged: true);
        } catch (_) {
          // The group is gone; fall back to the group screen.
        }
      }
    } finally {
      if (!_disposed) {
        _restoring = false;
        notifyListeners();
      }
    }
  }

  /// Returns an error message, or null on success.
  String? signIn(String rawName) {
    final error = validateName(rawName);
    if (error != null) return error;
    _userName = rawName.trim();
    _persist();
    notifyListeners();
    return null;
  }

  void signOut() {
    leaveGroup();
    _userName = null;
    _resumeTimer?.cancel();
    _sharingPaused = false;
    _pausedUntil = null;
    _alerts = const AlertSettings();
    store.clear().catchError((_) {});
    notifyListeners();
  }

  Future<bool> createGroup() =>
      _runGroupCall(() => repository.createGroup(userName: _userName!));

  Future<bool> joinGroup(String code) => _runGroupCall(
      () => repository.joinGroup(code: code, userName: _userName!));

  Future<bool> _runGroupCall(Future<Group> Function() call) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final group = await call();
      if (_disposed) return false;
      await _enterGroup(group);
      if (_pendingJoinCode == group.code) _pendingJoinCode = null;
      return true;
    } on GroupNotFoundException catch (e) {
      _error = e.toString();
      return false;
    } catch (_) {
      _error = 'Something went wrong. Try again.';
      return false;
    } finally {
      if (!_disposed) {
        _busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> _enterGroup(Group group, {bool acknowledged = false}) async {
    _group = group;
    _codeAcknowledged = acknowledged;
    _venue = await repository.loadVenue(group.code);
    if (_disposed) return;
    _router = VenueRouter(_venue!);
    _cachedRouteKey = null;
    // Start the user near the entrance, on the ground floor.
    _userPosition = Geo.offset(_venue!.origin, north: -30, east: -35);
    _userFloor = 0;
    _resetAlertTracking();
    await _friendsSub?.cancel();
    await _meetingSub?.cancel();
    await _messagesSub?.cancel();
    _friendsSub = repository.watchFriends(group.code).listen(_onFriends);
    _meetingSub =
        repository.watchMeetingPoint(group.code).listen(_onMeetingPoint);
    _messagesSub = repository.watchMessages(group.code).listen(_onMessages);
    unawaited(repository
        .setSharing(group.code, sharing: !_sharingPaused)
        .catchError((_) {}));
    _reportLocation();
    _persist();
  }

  void acknowledgeGroupCode() {
    _codeAcknowledged = true;
    _persist();
    notifyListeners();
  }

  void leaveGroup() {
    _friendsSub?.cancel();
    _meetingSub?.cancel();
    _messagesSub?.cancel();
    _friendsSub = null;
    _meetingSub = null;
    _messagesSub = null;
    _group = null;
    _venue = null;
    _router = null;
    _cachedRouteKey = null;
    _userFloor = 0;
    _friends = const [];
    _selectedFriendId = null;
    _targetMeeting = false;
    _meeting = null;
    _messages = const [];
    _readCount = 0;
    _routeStartDistance = null;
    _error = null;
    _resetAlertTracking();
    _persist();
    notifyListeners();
  }

  // ---- Invites -------------------------------------------------------------

  /// A join code from an invite link, waiting for the user to accept it.
  String? get pendingJoinCode => _pendingJoinCode;

  void clearPendingJoin() {
    _pendingJoinCode = null;
    notifyListeners();
  }

  /// Returns the code if [raw] is a valid join code, else null.
  static String? parseInviteCode(String? raw) {
    if (raw == null || JoinCode.validate(raw) != null) return null;
    return JoinCode.normalize(raw);
  }

  /// Link that opens the app with the group code filled in.
  static String inviteLinkFor(Uri base, String code) => Uri(
        scheme: base.scheme,
        host: base.host,
        port: base.hasPort ? base.port : null,
        path: base.path.isEmpty ? '/' : base.path,
        queryParameters: {'join': code},
      ).toString();

  /// Shareable link for the current group, or null when there is no web
  /// address to point it at (e.g. the Android app before the web version is
  /// hosted; set one with `--dart-define=INVITE_BASE_URL=https://...`).
  String? get inviteLink {
    final g = _group;
    if (g == null) return null;
    bool isWeb(Uri? u) =>
        u != null && (u.scheme == 'http' || u.scheme == 'https');
    var base = inviteBase;
    if (!isWeb(base)) {
      const configured = String.fromEnvironment('INVITE_BASE_URL');
      base = configured.isEmpty ? null : Uri.tryParse(configured);
    }
    return isWeb(base) ? inviteLinkFor(base!, g.code) : null;
  }

  // ---- Members -------------------------------------------------------------

  bool get canRemoveMembers => _group?.isOwner ?? false;

  Future<void> removeMember(String friendId) async {
    final g = _group;
    if (g == null || !canRemoveMembers) return;
    await repository.removeMember(g.code, friendId);
  }

  // ---- Friends -------------------------------------------------------------

  List<Friend> get friends => _friends;
  String? get selectedFriendId => _targetMeeting ? null : _selectedFriendId;

  Friend? get selectedFriend =>
      _targetMeeting ? null : friendById(_selectedFriendId);

  Friend? friendById(String? id) {
    for (final f in _friends) {
      if (f.id == id) return f;
    }
    return null;
  }

  int indexOfFriend(String id) => _friends.indexWhere((f) => f.id == id);

  bool isInVenue(Friend f) {
    final v = _venue;
    if (v == null) return true;
    final l = Geo.toLocal(v.origin, f.position);
    return v.containsLocal(l.east, l.north);
  }

  void _onFriends(List<Friend> list) {
    _friends = list;
    _checkAlerts();
    notifyListeners();
  }

  // ---- Target --------------------------------------------------------------

  /// What the finding modes guide you to.
  Target? get target {
    if (_targetMeeting) {
      final m = _meeting;
      if (m == null) return null;
      return Target(
        kind: TargetKind.meetingPoint,
        id: Target.meetingId,
        name: 'Meeting point',
        position: m.position,
        floor: m.floor,
      );
    }
    final f = selectedFriend;
    if (f == null) return null;
    return Target(
      kind: TargetKind.friend,
      id: f.id,
      name: f.name,
      position: f.position,
      floor: f.floor,
    );
  }

  void selectFriend(String id) {
    final f = friendById(id);
    if (f == null) return;
    _targetMeeting = false;
    _selectedFriendId = id;
    _routeStartDistance = route?.length ?? distanceTo(f);
    notifyListeners();
  }

  void targetMeetingPoint() {
    final m = _meeting;
    if (m == null) return;
    _targetMeeting = true;
    _routeStartDistance = route?.length ?? distanceToPoint(m.position);
    notifyListeners();
  }

  // ---- Walking route -------------------------------------------------------

  VenueRouter? _router;
  RoutePlan? _cachedRoute;
  String? _cachedRouteKey;

  /// The walking route to the target along the venue's walkways, with
  /// turn-by-turn steps. Null without a target or walkway data.
  RoutePlan? get route {
    final t = target;
    final v = _venue;
    final router = _router;
    if (t == null || v == null || router == null) return null;
    final key = '${userPosition.lat},${userPosition.lng},$_userFloor|'
        '${t.id},${t.position.lat},${t.position.lng},${t.floor}';
    if (key != _cachedRouteKey) {
      final from = Geo.toLocal(v.origin, userPosition);
      final to = Geo.toLocal(v.origin, t.position);
      _cachedRoute = router.route(
        fromX: from.east,
        fromY: from.north,
        fromFloor: _userFloor,
        toX: to.east,
        toY: to.north,
        toFloor: t.floor,
        targetName: t.isMeetingPoint ? 'the meeting point' : t.name,
      );
      _cachedRouteKey = key;
    }
    return _cachedRoute;
  }

  /// Walking distance to the target: along the route when there is one,
  /// otherwise straight-line.
  double? get walkingDistance {
    final t = target;
    if (t == null) return null;
    return route?.length ?? distanceToPoint(t.position);
  }

  // ---- Position and heading ------------------------------------------------

  GeoPoint get userPosition => _userPosition ?? const GeoPoint(0, 0);

  /// The floor you are on. Walking up the stairs on a route changes it.
  int get userFloor => _userFloor;
  int _userFloor = 0;
  double get heading => _heading;
  late final ValueNotifier<double> _headingNotifier;

  /// Listen to this (e.g. with ValueListenableBuilder) to follow the heading.
  /// [AppState] itself does not notify on heading changes.
  ValueListenable<double> get headingChanges => _headingNotifier;
  bool get headingIsSimulated => headingSource.isSimulated;

  void setHeading(double degrees) => headingSource.setHeading(degrees);

  double distanceToPoint(GeoPoint p) => Geo.distanceMeters(userPosition, p);
  double bearingToPoint(GeoPoint p) => Geo.bearingDeg(userPosition, p);
  double distanceTo(Friend f) => distanceToPoint(f.position);
  double bearingTo(Friend f) => bearingToPoint(f.position);

  /// Where the friend is relative to where the user faces, in (-180, 180].
  /// Negative is to the left.
  double relativeBearingTo(Friend f) =>
      Geo.signedDeltaDeg(_heading, bearingTo(f));

  double? get selectedDistance {
    final t = target;
    return t == null ? null : distanceToPoint(t.position);
  }

  double? get selectedBearing {
    final t = target;
    return t == null ? null : bearingToPoint(t.position);
  }

  double? get selectedRelativeBearing {
    final b = selectedBearing;
    return b == null ? null : Geo.signedDeltaDeg(_heading, b);
  }

  /// Distance to the target when it was selected, for route progress.
  double? get routeStartDistance => _routeStartDistance;

  /// Simulated walking: moves the user [meters] along the route (up the
  /// stairs if it goes there), or straight at the target without one.
  void walkTowardTarget([double meters = 3]) {
    final t = target;
    if (t == null) return;
    final r = route;
    final v = _venue;
    if (r == null || v == null) {
      setUserPosition(Geo.moveToward(userPosition, t.position, meters));
      return;
    }
    final p = r.pointAt(meters);
    setUserPosition(Geo.offset(v.origin, north: p.y, east: p.x),
        floor: p.floor);
  }

  /// Puts the user at an exact point (tap on the map, or tests). [floor]
  /// defaults to the current one.
  void setUserPosition(GeoPoint p, {int? floor}) {
    _userPosition = p;
    if (floor != null) _userFloor = floor;
    _reportLocation();
    _checkAlerts();
    notifyListeners();
  }

  void _reportLocation() {
    final g = _group;
    final p = _userPosition;
    if (g == null || p == null || _sharingPaused) return;
    unawaited(repository.updateMyLocation(g.code, p).catchError((_) {}));
  }

  // ---- Sharing -------------------------------------------------------------

  bool get sharingPaused => _sharingPaused;

  /// When sharing resumes by itself. Null while sharing, or when paused
  /// until the user turns it back on.
  DateTime? get pausedUntil => _pausedUntil;

  /// Hides the user's location for [duration], or until resumed when null.
  void pauseSharing([Duration? duration]) {
    _sharingPaused = true;
    _pausedUntil = duration == null ? null : _clock().add(duration);
    _scheduleResume();
    _sendSharing();
    _persist();
    notifyListeners();
  }

  void resumeSharing() {
    _resumeTimer?.cancel();
    _resumeTimer = null;
    _sharingPaused = false;
    _pausedUntil = null;
    _sendSharing();
    _reportLocation();
    _persist();
    notifyListeners();
  }

  void _scheduleResume() {
    _resumeTimer?.cancel();
    final until = _pausedUntil;
    if (until == null) return;
    var wait = until.difference(_clock());
    if (wait.isNegative) wait = Duration.zero;
    _resumeTimer = Timer(wait, () {
      if (_disposed) return;
      resumeSharing();
      _notice(
          NoticeKind.sharing, 'Your location is visible to the group again');
    });
  }

  void _sendSharing() {
    final g = _group;
    if (g == null) return;
    unawaited(repository
        .setSharing(g.code, sharing: !_sharingPaused)
        .catchError((_) {}));
  }

  // ---- Meeting point -------------------------------------------------------

  MeetingPoint? get meetingPoint => _meeting;
  bool get targetIsMeetingPoint => _targetMeeting;

  Future<void> setMeetingPoint({
    required GeoPoint position,
    required int floor,
    required String label,
    String? poiId,
  }) async {
    final g = _group;
    if (g == null) return;
    await repository.setMeetingPoint(
      g.code,
      MeetingPoint(
        position: position,
        floor: floor,
        label: label,
        setBy: _userName ?? 'You',
        poiId: poiId,
      ),
    );
  }

  Future<void> setMeetingAtPoi(Poi poi) {
    final v = _venue!;
    return setMeetingPoint(
      position: Geo.offset(v.origin, north: poi.y, east: poi.x),
      floor: poi.floor,
      label: poi.name,
      poiId: poi.id,
    );
  }

  Future<void> clearMeetingPoint() async {
    final g = _group;
    if (g == null) return;
    await repository.setMeetingPoint(g.code, null);
  }

  void _onMeetingPoint(MeetingPoint? m) {
    _meeting = m;
    _atMeeting.clear();
    if (m != null && _targetMeeting) {
      _routeStartDistance = route?.length ?? distanceToPoint(m.position);
    }
    _checkAlerts(silent: true);
    notifyListeners();
  }

  // ---- Messages ------------------------------------------------------------

  List<ChatMessage> get messages => _messages;

  int get unreadCount =>
      _messages.skip(_readCount).where((m) => !m.isMine).length;

  /// Set by the messages screen so incoming messages count as read and do
  /// not pop up a notice.
  set messagesOpen(bool open) => _messagesOpen = open;

  void markMessagesRead() {
    if (_readCount == _messages.length) return;
    _readCount = _messages.length;
    notifyListeners();
  }

  Future<void> sendMessage(String text, {String? toId}) async {
    final g = _group;
    if (g == null) return;
    await repository.sendMessage(
      g.code,
      fromName: _userName ?? 'You',
      text: text,
      toId: toId,
    );
  }

  void _onMessages(List<ChatMessage> list) {
    if (!_messagesPrimed) {
      // History from before you opened the app is not "new".
      _messagesPrimed = true;
      _messages = list;
      _readCount = list.length;
      notifyListeners();
      return;
    }
    final before = _messages.length;
    _messages = list;
    if (_readCount > list.length) _readCount = list.length;
    for (final m in list.skip(before)) {
      if (m.isMine || _messagesOpen) continue;
      _notice(NoticeKind.message, '${m.fromName}: ${m.text}');
    }
    if (_messagesOpen) _readCount = list.length;
    notifyListeners();
  }

  // ---- Alerts --------------------------------------------------------------

  AlertSettings get alerts => _alerts;

  /// In-app alerts as they happen.
  Stream<AppNotice> get notices => _noticeCtl.stream;

  void updateAlerts(AlertSettings settings) {
    _alerts = settings;
    _near.clear();
    _checkAlerts(silent: true);
    _persist();
    notifyListeners();
  }

  void _resetAlertTracking() {
    _near.clear();
    _inVenue.clear();
    _atMeeting.clear();
    _alertsPrimed = false;
    _messagesPrimed = false;
  }

  /// Fires alerts on changes only. The first look at the group is silent.
  void _checkAlerts({bool silent = false}) {
    if (_venue == null || _friends.isEmpty) return;
    final quiet = silent || !_alertsPrimed;
    final radius = _alerts.nearbyRadius;
    final m = _meeting;

    for (final f in _friends) {
      final d = distanceTo(f);
      final wasNear = _near[f.id] ?? false;
      // 5 m of slack before "nearby" resets, so alerts don't flicker.
      final near = radius != null && (wasNear ? d <= radius + 5 : d <= radius);
      if (!quiet && near && !wasNear) {
        _notice(NoticeKind.nearby,
            '${f.name} is nearby (${Geo.formatDistance(d)})');
      }
      _near[f.id] = near;

      final inside = isInVenue(f);
      final wasInside = _inVenue[f.id];
      if (!quiet &&
          _alerts.leftVenue &&
          wasInside != null &&
          wasInside != inside) {
        _notice(
          inside ? NoticeKind.backInVenue : NoticeKind.leftVenue,
          inside
              ? '${f.name} is back in the venue'
              : '${f.name} left the venue',
        );
      }
      _inVenue[f.id] = inside;

      final atMeeting = m != null &&
          f.floor == m.floor &&
          Geo.distanceMeters(f.position, m.position) <= 5;
      final wasAt = _atMeeting[f.id];
      if (!quiet && _alerts.meetingArrival && atMeeting && wasAt == false) {
        _notice(
            NoticeKind.meetingArrival, '${f.name} reached the meeting point');
      }
      _atMeeting[f.id] = atMeeting;
    }
    if (!silent) _alertsPrimed = true;
  }

  void _notice(NoticeKind kind, String text) {
    if (!_noticeCtl.isClosed) _noticeCtl.add(AppNotice(kind, text));
  }

  // ---- Persistence ---------------------------------------------------------

  void _persist() {
    if (_disposed) return;
    final group = _group;
    unawaited(store
        .save(SavedSession(
          userName: _userName,
          group: group,
          pausedUntil: _pausedUntil,
          pausedIndefinitely: _sharingPaused && _pausedUntil == null,
          alerts: _alerts,
        ))
        .catchError((_) {}));
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _resumeTimer?.cancel();
    _headingSub?.cancel();
    _friendsSub?.cancel();
    _meetingSub?.cancel();
    _messagesSub?.cancel();
    _noticeCtl.close();
    _headingNotifier.dispose();
    repository.dispose();
    headingSource.dispose();
    super.dispose();
  }
}
