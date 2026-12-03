import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/models/alert_settings.dart';
import 'package:party_find_me/models/app_notice.dart';
import 'package:party_find_me/models/chat_message.dart';
import 'package:party_find_me/models/group.dart';
import 'package:party_find_me/models/target.dart';
import 'package:party_find_me/services/geo.dart';
import 'package:party_find_me/services/heading_source.dart';
import 'package:party_find_me/services/session_store.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';
import 'package:party_find_me/state/app_state.dart';

void main() {
  const venue = SimulatedFriendRepository.venue;
  late SimulatedFriendRepository repo;
  late MemorySessionStore store;
  late AppState state;
  late List<AppNotice> notices;

  AppState make({SavedSession? saved}) {
    repo = SimulatedFriendRepository(
      seed: 3,
      autoTick: false,
      latency: Duration.zero,
      replyDelay: const Duration(milliseconds: 10),
      leaveChance: 0,
    );
    store = MemorySessionStore(saved);
    final s = AppState(
      repository: repo,
      headingSource: SimulatedHeadingSource(),
      store: store,
    );
    notices = [];
    s.notices.listen(notices.add);
    return s;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> joinDemo() async {
    state.signIn('Ana');
    expect(await state.joinGroup('PARTY1'), isTrue);
    await settle();
  }

  setUp(() => state = make());
  tearDown(() => state.dispose());

  group('pause sharing', () {
    test('timed pause resumes by itself and tells the group', () async {
      await joinDemo();
      state.pauseSharing(const Duration(milliseconds: 40));
      await settle();
      expect(state.sharingPaused, isTrue);
      expect(state.pausedUntil, isNotNull);
      expect(repo.isUserSharing('PARTY1'), isFalse);
      expect(store.saved!.pausedUntil, state.pausedUntil);

      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(state.sharingPaused, isFalse);
      expect(repo.isUserSharing('PARTY1'), isTrue);
      expect(notices.map((n) => n.kind), contains(NoticeKind.sharing));
    });

    test('location is not reported while paused', () async {
      await joinDemo();
      state.pauseSharing();
      final reported = repo.lastReportedPosition('PARTY1');
      state.setUserPosition(Geo.offset(venue.origin, east: 7));
      await settle();
      expect(repo.lastReportedPosition('PARTY1'), reported);
      state.resumeSharing();
      await settle();
      expect(repo.lastReportedPosition('PARTY1'), state.userPosition);
    });
  });

  group('remember me', () {
    test('saves name, group and settings, and restores them', () async {
      await joinDemo();
      state.pauseSharing();
      state.updateAlerts(const AlertSettings(nearbyRadius: 25));
      final saved = store.saved!;
      expect(saved.userName, 'Ana');
      expect(saved.group!.code, 'PARTY1');
      expect(saved.pausedIndefinitely, isTrue);
      state.dispose();

      // Simulate a page reload with the same storage.
      state = make(
          saved: SavedSession.fromJson(jsonDecode(jsonEncode(saved.toJson()))));
      await state.restore();
      await settle();
      expect(state.userName, 'Ana');
      expect(state.group!.code, 'PARTY1');
      expect(state.showNewGroupCode, isFalse);
      expect(state.friends, isNotEmpty);
      expect(state.sharingPaused, isTrue);
      expect(state.alerts.nearbyRadius, 25);
    });

    test('an expired pause is dropped on restore', () async {
      state.dispose();
      state = make(
        saved: SavedSession(
          userName: 'Ana',
          pausedUntil: DateTime.now().subtract(const Duration(minutes: 1)),
        ),
      );
      await state.restore();
      expect(state.userName, 'Ana');
      expect(state.sharingPaused, isFalse);
    });

    test('bad saved data is ignored', () {
      expect(SavedSession.fromJson('nonsense'), isNull);
      final s = SavedSession.fromJson({
        'userName': 5,
        'group': {'code': 'x'}
      });
      expect(s!.userName, isNull);
      expect(s.group, isNull);
    });

    test('sign out clears storage', () async {
      await joinDemo();
      state.signOut();
      await settle();
      expect(store.saved, isNull);
    });
  });

  group('alerts', () {
    test('nearby fires once on approach, again after moving away', () async {
      await joinDemo();
      final f = state.friends.first;
      final me = state.userPosition;
      repo.moveFriendTo('PARTY1', f.id, Geo.offset(me, north: 40));
      await settle();
      notices.clear();

      repo.moveFriendTo('PARTY1', f.id, Geo.offset(me, north: 6));
      await settle();
      repo.moveFriendTo('PARTY1', f.id, Geo.offset(me, north: 12));
      await settle(); // still within 10 m + 5 m slack
      expect(notices.where((n) => n.kind == NoticeKind.nearby), hasLength(1));
      expect(notices.first.text, '${f.name} is nearby (6 m)');

      repo.moveFriendTo('PARTY1', f.id, Geo.offset(me, north: 30));
      await settle();
      repo.moveFriendTo('PARTY1', f.id, Geo.offset(me, north: 5));
      await settle();
      expect(notices.where((n) => n.kind == NoticeKind.nearby), hasLength(2));
    });

    test('turning nearby alerts off silences them', () async {
      await joinDemo();
      state.updateAlerts(state.alerts.copyWith(nearbyRadius: null));
      final f = state.friends.first;
      repo.moveFriendTo(
          'PARTY1', f.id, Geo.offset(state.userPosition, north: 2));
      await settle();
      expect(notices.where((n) => n.kind == NoticeKind.nearby), isEmpty);
    });

    test('leaving and coming back to the venue', () async {
      await joinDemo();
      state.updateAlerts(state.alerts.copyWith(nearbyRadius: null));
      final f = state.friends[1];
      repo.moveFriendTo(
          'PARTY1', f.id, Geo.offset(venue.origin, north: -80, east: -80));
      await settle();
      expect(notices.last.text, '${f.name} left the venue');
      expect(state.isInVenue(state.friendById(f.id)!), isFalse);

      repo.moveFriendTo('PARTY1', f.id, venue.origin, floor: 0);
      await settle();
      expect(notices.last.text, '${f.name} is back in the venue');
    });

    test('reaching the meeting point', () async {
      await joinDemo();
      state.updateAlerts(state.alerts.copyWith(nearbyRadius: null));
      await state.setMeetingAtPoi(venue.poiById('bar')!);
      await settle();
      final f = state.friends.firstWhere((x) => x.floor == 0);
      repo.moveFriendTo('PARTY1', f.id, state.meetingPoint!.position, floor: 0);
      await settle();
      expect(notices.last.kind, NoticeKind.meetingArrival);
      expect(notices.last.text, '${f.name} reached the meeting point');
    });

    test('friends already nearby when you join do not alert', () async {
      final far = repo.friendsOf('PARTY1');
      expect(far, isNotEmpty);
      // Put a friend right where the user will start.
      final start = Geo.offset(venue.origin, north: -30, east: -35);
      repo.moveFriendTo('PARTY1', 'f0', Geo.offset(start, north: 1));
      await joinDemo();
      expect(notices.where((n) => n.kind == NoticeKind.nearby), isEmpty);
    });
  });

  group('messages', () {
    test('replies count as unread and pop a notice', () async {
      await joinDemo();
      await state.sendMessage(QuickMessages.onMyWay, toId: 'f0');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(state.messages, hasLength(2));
      expect(state.unreadCount, 1);
      expect(notices.last.kind, NoticeKind.message);
      state.markMessagesRead();
      expect(state.unreadCount, 0);
    });

    test('no notice while the messages screen is open', () async {
      await joinDemo();
      state.messagesOpen = true;
      await state.sendMessage(QuickMessages.onMyWay, toId: 'f0');
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(notices.where((n) => n.kind == NoticeKind.message), isEmpty);
      expect(state.unreadCount, 0);
    });
  });

  group('meeting point target', () {
    test('targeting and clearing the meeting point', () async {
      await joinDemo();
      state.targetMeetingPoint(); // nothing to target yet
      expect(state.target, isNull);

      await state.setMeetingAtPoi(venue.poiById('stage')!);
      await settle();
      state.targetMeetingPoint();
      final t = state.target!;
      expect(t.kind, TargetKind.meetingPoint);
      expect(t.id, Target.meetingId);
      expect(state.selectedDistance,
          closeTo(state.distanceToPoint(state.meetingPoint!.position), 1e-9));

      await state.clearMeetingPoint();
      await settle();
      expect(state.target, isNull);

      state.selectFriend('f0');
      expect(state.target!.kind, TargetKind.friend);
    });
  });

  group('members and invites', () {
    test('only the organiser can remove members', () async {
      await joinDemo();
      await state.removeMember('f1');
      await settle();
      expect(state.friendById('f1'), isNotNull);

      state.leaveGroup();
      expect(await state.createGroup(), isTrue);
      await settle();
      expect(state.canRemoveMembers, isTrue);
      await state.removeMember('f1');
      await settle();
      expect(state.friendById('f1'), isNull);
    });

    test('invite codes and links', () {
      expect(AppState.parseInviteCode('party1'), 'PARTY1');
      expect(AppState.parseInviteCode('bad'), isNull);
      expect(AppState.parseInviteCode(null), isNull);
      expect(
        AppState.inviteLinkFor(Uri.parse('http://localhost:5055/#/'), 'ABC234'),
        'http://localhost:5055/?join=ABC234',
      );
      expect(
        AppState.inviteLinkFor(
            Uri.parse('https://example.com/app/?x=1'), 'ABC234'),
        'https://example.com/app/?join=ABC234',
      );
    });

    test('joining the invited group clears the invite', () async {
      state.dispose();
      repo = SimulatedFriendRepository(
          seed: 3, autoTick: false, latency: Duration.zero, leaveChance: 0);
      state = AppState(
        repository: repo,
        headingSource: SimulatedHeadingSource(),
        inviteCode: 'party1',
      );
      expect(state.pendingJoinCode, 'PARTY1');
      state.signIn('Ana');
      await state.joinGroup('PARTY1');
      expect(state.pendingJoinCode, isNull);
    });
  });

  test('group json round-trips', () {
    const g = Group(code: 'ABC234', name: 'G', isOwner: true);
    final back = Group.fromJson(g.toJson())!;
    expect(back.code, 'ABC234');
    expect(back.isOwner, isTrue);
    expect(Group.fromJson({'code': 'bad', 'name': 'x'}), isNull);
  });
}
