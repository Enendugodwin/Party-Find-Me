import 'dart:async';
import 'dart:math' as math;

import '../models/chat_message.dart';
import '../models/friend.dart';
import '../models/geo_point.dart';
import '../models/group.dart';
import '../models/meeting_point.dart';
import '../models/venue.dart';
import '../models/walkway.dart';
import 'friend_repository.dart';
import 'geo.dart';

/// In-memory stand-in for the backend.
///
/// Friends walk around the venue on a timer, head to the meeting point when
/// one is set, sometimes step outside for a while, and reply to messages.
/// Tests use [tick], [moveFriendTo] and small delays to make this
/// deterministic.
class SimulatedFriendRepository implements FriendRepository {
  SimulatedFriendRepository({
    int? seed,
    this.tickInterval = const Duration(seconds: 1),
    this.autoTick = true,
    this.latency = const Duration(milliseconds: 250),
    this.replyDelay = const Duration(milliseconds: 1500),
    this.leaveChance = 1 / 600,
  }) : _random = math.Random(seed);

  static const demoCode = 'PARTY1';

  final Duration tickInterval;
  final bool autoTick;

  /// Fake network delay for create/join, so loading states are visible.
  final Duration latency;

  /// How long a friend takes to answer a message.
  final Duration replyDelay;

  /// Chance per tick that a walking friend heads outside.
  final double leaveChance;

  final math.Random _random;
  final Set<String> _codes = {demoCode};
  final Map<String, _SimGroup> _groups = {};
  final Set<Timer> _replyTimers = {};
  Timer? _timer;
  bool _disposed = false;
  int _nextMessageId = 0;

  static const Venue venue = Venue(
    name: 'The Warehouse',
    // On land in Shoreditch, East London (a made-up venue on a real block).
    origin: GeoPoint(51.5206, -0.0716),
    halfWidth: 60,
    halfHeight: 45,
    floors: [
      VenueFloor(name: 'Ground', zones: [
        Zone(
            name: 'Dance floor',
            left: -30,
            top: 25,
            right: 20,
            bottom: -15,
            kind: PoiKind.stage),
        Zone(
            name: 'Main bar',
            left: 30,
            top: 40,
            right: 58,
            bottom: 10,
            kind: PoiKind.bar),
        Zone(
            name: 'Foyer',
            left: -58,
            top: -20,
            right: -25,
            bottom: -43,
            kind: PoiKind.entrance),
      ]),
      VenueFloor(name: 'Mezzanine', zones: [
        Zone(
            name: 'Lounge',
            left: -55,
            top: 40,
            right: -10,
            bottom: 5,
            kind: PoiKind.lounge),
        Zone(
            name: 'Balcony bar',
            left: 10,
            top: 0,
            right: 55,
            bottom: -35,
            kind: PoiKind.bar),
      ]),
    ],
    pois: [
      Poi(
          id: 'stage',
          name: 'Main stage',
          kind: PoiKind.stage,
          floor: 0,
          x: -5,
          y: 22),
      Poi(
          id: 'bar',
          name: 'Main bar',
          kind: PoiKind.bar,
          floor: 0,
          // Below the zone's center, so the pin doesn't cover the zone label.
          x: 44,
          y: 16),
      Poi(
          id: 'entrance',
          name: 'Entrance',
          kind: PoiKind.entrance,
          floor: 0,
          x: -45,
          y: -38),
      Poi(
          id: 'wc0',
          name: 'Restrooms',
          kind: PoiKind.restroom,
          floor: 0,
          x: 45,
          y: -35),
      Poi(
          id: 'lounge',
          name: 'Lounge',
          kind: PoiKind.lounge,
          floor: 1,
          x: -32,
          y: 22),
      Poi(
          id: 'balcony',
          name: 'Balcony bar',
          kind: PoiKind.bar,
          floor: 1,
          x: 32,
          y: -18),
    ],
    entranceNodeId: 'g_entrance',
    // Corridors and open floor you can walk across. Meters from the center.
    walkNodes: [
      // Ground floor
      WalkNode('g_entrance', -45, -38, 0, label: 'Entrance'),
      WalkNode('g_foyer', -40, -28, 0, label: 'Foyer'),
      WalkNode('g_hall_w', -40, -22, 0, label: 'Foyer doors'),
      WalkNode('g_hall_1', -20, -22, 0),
      WalkNode('g_hall_2', 0, -22, 0, label: 'Dance floor entrance'),
      WalkNode('g_hall_3', 25, -22, 0),
      WalkNode('g_hall_e', 45, -22, 0),
      WalkNode('g_wc', 45, -35, 0, label: 'Restrooms'),
      WalkNode('g_df_s', 0, -15, 0, label: 'Dance floor'),
      WalkNode('g_df', 0, 5, 0, label: 'Dance floor'),
      WalkNode('g_stage', 0, 20, 0, label: 'Main stage'),
      WalkNode('g_df_w', -28, 5, 0),
      WalkNode('g_df_e', 18, 5, 0),
      WalkNode('g_east_1', 25, 5, 0),
      WalkNode('g_east_2', 25, 25, 0),
      WalkNode('g_bar', 44, 16, 0, label: 'Main bar'),
      WalkNode('g_west_1', -45, 5, 0),
      WalkNode('g_west_2', -45, 30, 0),
      WalkNode('g_stairs', -45, 38, 0, label: 'Stairs'),
      // Mezzanine
      WalkNode('m_stairs', -45, 38, 1, label: 'Stairs'),
      WalkNode('m_landing', -40, 30, 1),
      WalkNode('m_lounge', -32, 22, 1, label: 'Lounge'),
      WalkNode('m_mid', -5, 15, 1),
      WalkNode('m_east', 20, 5, 1),
      WalkNode('m_rail', 30, -5, 1),
      WalkNode('m_balcony', 32, -18, 1, label: 'Balcony bar'),
    ],
    walkEdges: [
      WalkEdge('g_entrance', 'g_foyer'),
      WalkEdge('g_foyer', 'g_hall_w'),
      WalkEdge('g_hall_w', 'g_hall_1'),
      WalkEdge('g_hall_1', 'g_hall_2'),
      WalkEdge('g_hall_2', 'g_hall_3'),
      WalkEdge('g_hall_3', 'g_hall_e'),
      WalkEdge('g_hall_e', 'g_wc'),
      WalkEdge('g_hall_2', 'g_df_s'),
      WalkEdge('g_df_s', 'g_df'),
      WalkEdge('g_df', 'g_stage'),
      WalkEdge('g_df', 'g_df_w'),
      WalkEdge('g_df', 'g_df_e'),
      WalkEdge('g_df_e', 'g_east_1'),
      WalkEdge('g_hall_3', 'g_east_1'),
      WalkEdge('g_east_1', 'g_east_2'),
      WalkEdge('g_east_2', 'g_bar'),
      WalkEdge('g_hall_w', 'g_west_1'),
      WalkEdge('g_west_1', 'g_df_w'),
      WalkEdge('g_west_1', 'g_west_2'),
      WalkEdge('g_west_2', 'g_stairs'),
      WalkEdge('g_stairs', 'm_stairs', stairs: true, cost: 15),
      WalkEdge('m_stairs', 'm_landing'),
      WalkEdge('m_landing', 'm_lounge'),
      WalkEdge('m_lounge', 'm_mid'),
      WalkEdge('m_mid', 'm_east'),
      WalkEdge('m_east', 'm_rail'),
      WalkEdge('m_rail', 'm_balcony'),
    ],
  );

  /// Inside the entrance, and a spot on the street outside it.
  static final GeoPoint _doorway =
      Geo.offset(venue.origin, north: -38, east: -45);
  static final GeoPoint _street =
      Geo.offset(venue.origin, north: -60, east: -72);

  static const _names = ['Maya', 'Leo', 'Priya', 'Sam', 'Jonah', 'Aisha'];

  // ---- Groups --------------------------------------------------------------

  @override
  Future<Group> createGroup({required String userName}) async {
    await Future<void>.delayed(latency);
    String code;
    do {
      code = List.generate(
              JoinCode.length,
              (_) =>
                  JoinCode.alphabet[_random.nextInt(JoinCode.alphabet.length)])
          .join();
    } while (_codes.contains(code));
    _codes.add(code);
    return Group(code: code, name: "$userName's group", isOwner: true);
  }

  @override
  Future<Group> joinGroup({
    required String code,
    required String userName,
  }) async {
    await Future<void>.delayed(latency);
    final normalized = JoinCode.normalize(code);
    if (JoinCode.validate(normalized) != null || !_codes.contains(normalized)) {
      throw GroupNotFoundException(normalized);
    }
    return Group(code: normalized, name: 'Group $normalized', isOwner: false);
  }

  /// The simulation forgets groups on reload, so any saved group is accepted.
  @override
  Future<Group> restoreGroup(Group saved, {required String userName}) async {
    if (JoinCode.validate(saved.code) != null) {
      throw GroupNotFoundException(saved.code);
    }
    _codes.add(saved.code);
    return saved;
  }

  @override
  Future<Venue> loadVenue(String groupCode) async => venue;

  // ---- Streams -------------------------------------------------------------

  @override
  Stream<List<Friend>> watchFriends(String groupCode) async* {
    final g = _group(groupCode);
    _startTimer();
    yield g.snapshot();
    yield* g.friendsCtl.stream;
  }

  @override
  Stream<MeetingPoint?> watchMeetingPoint(String groupCode) async* {
    final g = _group(groupCode);
    yield g.meeting;
    yield* g.meetingCtl.stream;
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String groupCode) async* {
    final g = _group(groupCode);
    yield List.unmodifiable(g.messages);
    yield* g.messagesCtl.stream;
  }

  /// Current friends for a group (seeds it if needed).
  List<Friend> friendsOf(String groupCode) => _group(groupCode).snapshot();

  // ---- Meeting point -------------------------------------------------------

  @override
  Future<void> setMeetingPoint(String groupCode, MeetingPoint? point) async {
    final g = _group(groupCode);
    g.meeting = point;
    if (!g.meetingCtl.isClosed) g.meetingCtl.add(point);
  }

  // ---- Messages ------------------------------------------------------------

  @override
  Future<void> sendMessage(
    String groupCode, {
    required String fromName,
    required String text,
    String? toId,
  }) async {
    final g = _group(groupCode);
    final to = toId == null ? null : g.byId(toId);
    g.addMessage(ChatMessage(
      id: 'm${_nextMessageId++}',
      fromId: ChatMessage.meId,
      fromName: fromName,
      toId: to?.friend.id,
      toName: to?.friend.name,
      text: text,
      sentAt: DateTime.now(),
    ));

    final List<_SimFriend> responders;
    if (to != null) {
      responders = [to];
    } else {
      final online = g.friends
          .where((f) => f.friend.status == FriendStatus.online)
          .toList()
        ..shuffle(_random);
      responders = online.take(2).toList();
    }
    for (var i = 0; i < responders.length; i++) {
      final f = responders[i];
      late final Timer timer;
      timer = Timer(replyDelay * (i + 1), () {
        _replyTimers.remove(timer);
        if (_disposed || !g.friends.contains(f)) return;
        final reply = _replyFor(g, f, text);
        if (reply == null) return;
        g.addMessage(ChatMessage(
          id: 'm${_nextMessageId++}',
          fromId: f.friend.id,
          fromName: f.friend.name,
          text: reply,
          sentAt: DateTime.now(),
        ));
      });
      _replyTimers.add(timer);
    }
  }

  String? _replyFor(_SimGroup g, _SimFriend f, String text) {
    if (f.friend.status == FriendStatus.away) return null;
    if (f.plan == _Plan.leaving || f.plan == _Plan.outside) {
      return 'I stepped outside for a bit. Back soon!';
    }
    switch (text) {
      case QuickMessages.whereAreYou:
        final l = Geo.toLocal(venue.origin, f.friend.position);
        final d = venue.describe(l.east, l.north, f.friend.floor);
        final where = d.inZone ? 'At the ${d.name}' : 'Near the ${d.name}';
        final floor = '${venue.floorName(f.friend.floor)} floor';
        return g.userSharing
            ? '$where, $floor'
            : "$where, $floor. I can't see you on the map though.";
      case QuickMessages.onMyWay:
        return 'Great, see you soon';
      case QuickMessages.meetAtPoint:
        final m = g.meeting;
        if (m == null) return "Where? I don't see a meeting point.";
        f.plan = _Plan.walking;
        return 'OK, heading to the meeting point';
      case QuickMessages.stayPut:
        f.plan = _Plan.waiting;
        f.ticksLeft = 90;
        return "OK, I'll wait here";
      case QuickMessages.foundYou:
        return 'Hey!';
      default:
        return 'Got it';
    }
  }

  // ---- Members and sharing ---------------------------------------------------

  @override
  Future<void> removeMember(String groupCode, String memberId) async {
    final g = _group(groupCode);
    g.friends.removeWhere((f) => f.friend.id == memberId);
    g.emitFriends();
  }

  @override
  Future<void> setSharing(String groupCode, {required bool sharing}) async {
    _group(groupCode).userSharing = sharing;
  }

  @override
  Future<void> updateMyLocation(String groupCode, GeoPoint position) async {
    _group(groupCode).userPosition = position;
  }

  /// Whether the group can currently see the user. For tests.
  bool isUserSharing(String groupCode) => _group(groupCode).userSharing;

  /// Last position the user reported. For tests.
  GeoPoint? lastReportedPosition(String groupCode) =>
      _group(groupCode).userPosition;

  /// Puts a friend at an exact spot and notifies listeners. For tests and
  /// demos.
  void moveFriendTo(String groupCode, String friendId, GeoPoint position,
      {int? floor}) {
    final g = _group(groupCode);
    final f = g.byId(friendId);
    if (f == null) return;
    f.friend = f.friend
        .copyWith(position: position, floor: floor, lastSeen: DateTime.now());
    f.plan = venueContains(position) ? _Plan.waiting : _Plan.outside;
    f.ticksLeft = 60;
    g.emitFriends();
  }

  static bool venueContains(GeoPoint p) {
    final l = Geo.toLocal(venue.origin, p);
    return venue.containsLocal(l.east, l.north);
  }

  // ---- Simulation ----------------------------------------------------------

  _SimGroup _group(String code) => _groups.putIfAbsent(code, () {
        final now = DateTime.now();
        final count = 4 + _random.nextInt(2);
        final friends = <_SimFriend>[];
        for (var i = 0; i < count; i++) {
          final east = (_random.nextDouble() * 2 - 1) * venue.halfWidth * 0.8;
          final north = (_random.nextDouble() * 2 - 1) * venue.halfHeight * 0.8;
          friends.add(_SimFriend(
            Friend(
              id: 'f$i',
              name: _names[i % _names.length],
              position: Geo.offset(venue.origin, north: north, east: east),
              floor: i == count - 1 ? 1 : 0,
              status: i == 2 ? FriendStatus.away : FriendStatus.online,
              lastSeen: now,
            ),
            _random.nextDouble() * 360,
          ));
        }
        return _SimGroup(friends);
      });

  void _startTimer() {
    if (!autoTick || _timer != null || _disposed) return;
    _timer = Timer.periodic(tickInterval, (_) => tick());
  }

  /// Moves every friend one step and notifies listeners.
  void tick({double stepMeters = 1.2}) {
    if (_disposed) return;
    final now = DateTime.now();
    for (final g in _groups.values) {
      for (final f in g.friends) {
        if (f.friend.status == FriendStatus.away) continue;
        _stepFriend(g, f, stepMeters);
        f.friend = f.friend.copyWith(lastSeen: now);
      }
      g.emitFriends();
    }
  }

  void _stepFriend(_SimGroup g, _SimFriend f, double step) {
    switch (f.plan) {
      case _Plan.waiting:
        if (--f.ticksLeft <= 0) f.plan = _Plan.walking;
      case _Plan.leaving:
        if (!f.pastDoor) {
          _walkTo(f, _doorway, step, floor: 0);
          if (f.friend.position == _doorway) f.pastDoor = true;
        } else {
          _walkTo(f, _street, step);
          if (f.friend.position == _street) {
            f.plan = _Plan.outside;
            f.ticksLeft = 40 + _random.nextInt(40);
          }
        }
      case _Plan.outside:
        if (--f.ticksLeft <= 0) f.plan = _Plan.returning;
      case _Plan.returning:
        _walkTo(f, _doorway, step, floor: 0);
        if (f.friend.position == _doorway) {
          f.plan = _Plan.walking;
          f.pastDoor = false;
        }
      case _Plan.walking:
        if (!venueContains(f.friend.position)) {
          f.plan = _Plan.returning;
          return;
        }
        if (_random.nextDouble() < leaveChance) {
          f.plan = _Plan.leaving;
          f.pastDoor = false;
          return;
        }
        final m = g.meeting;
        if (m != null) {
          if (Geo.distanceMeters(f.friend.position, m.position) <= 2.5) {
            f.friend = f.friend.copyWith(floor: m.floor);
          } else {
            _walkTo(f, m.position, step);
          }
          return;
        }
        _wander(f, step);
    }
  }

  void _walkTo(_SimFriend f, GeoPoint target, double step, {int? floor}) {
    f.friend = f.friend.copyWith(
      position: Geo.moveToward(f.friend.position, target, step),
      floor: floor,
    );
  }

  void _wander(_SimFriend f, double step) {
    var h = f.heading + (_random.nextDouble() * 2 - 1) * 35;
    var next = _stepAlong(f.friend.position, h, step);
    if (!_insideWalls(next)) {
      // Turn around at the walls.
      h += 180;
      next = _stepAlong(f.friend.position, h, step);
    }
    f.heading = Geo.normalizeDeg(h);
    f.friend = f.friend.copyWith(position: next);
  }

  GeoPoint _stepAlong(GeoPoint p, double headingDeg, double meters) {
    final r = headingDeg * math.pi / 180;
    return Geo.offset(p,
        north: meters * math.cos(r), east: meters * math.sin(r));
  }

  bool _insideWalls(GeoPoint p) {
    final l = Geo.toLocal(venue.origin, p);
    return l.east.abs() < venue.halfWidth * 0.9 &&
        l.north.abs() < venue.halfHeight * 0.9;
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    for (final t in _replyTimers) {
      t.cancel();
    }
    _replyTimers.clear();
    for (final g in _groups.values) {
      g.close();
    }
  }
}

enum _Plan { walking, waiting, leaving, outside, returning }

class _SimFriend {
  _SimFriend(this.friend, this.heading);

  Friend friend;
  double heading;
  _Plan plan = _Plan.walking;
  int ticksLeft = 0;
  bool pastDoor = false;
}

class _SimGroup {
  _SimGroup(this.friends);

  final List<_SimFriend> friends;
  final List<ChatMessage> messages = [];
  MeetingPoint? meeting;
  bool userSharing = true;
  GeoPoint? userPosition;

  final friendsCtl = StreamController<List<Friend>>.broadcast();
  final meetingCtl = StreamController<MeetingPoint?>.broadcast();
  final messagesCtl = StreamController<List<ChatMessage>>.broadcast();

  List<Friend> snapshot() => List.unmodifiable(friends.map((f) => f.friend));

  _SimFriend? byId(String id) {
    for (final f in friends) {
      if (f.friend.id == id) return f;
    }
    return null;
  }

  void emitFriends() {
    if (!friendsCtl.isClosed) friendsCtl.add(snapshot());
  }

  void addMessage(ChatMessage m) {
    messages.add(m);
    if (!messagesCtl.isClosed) messagesCtl.add(List.unmodifiable(messages));
  }

  void close() {
    friendsCtl.close();
    meetingCtl.close();
    messagesCtl.close();
  }
}
