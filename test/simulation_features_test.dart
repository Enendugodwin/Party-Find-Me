import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/models/chat_message.dart';
import 'package:party_find_me/models/friend.dart';
import 'package:party_find_me/models/group.dart';
import 'package:party_find_me/models/meeting_point.dart';
import 'package:party_find_me/services/geo.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';

void main() {
  const code = 'PARTY1';
  const venue = SimulatedFriendRepository.venue;
  late SimulatedFriendRepository repo;

  SimulatedFriendRepository make({double leaveChance = 0}) =>
      SimulatedFriendRepository(
        seed: 5,
        autoTick: false,
        latency: Duration.zero,
        replyDelay: const Duration(milliseconds: 10),
        leaveChance: leaveChance,
      );

  setUp(() => repo = make());
  tearDown(() => repo.dispose());

  Future<List<ChatMessage>> messagesAfter(Duration wait) async {
    await Future<void>.delayed(wait);
    return repo.watchMessages(code).first;
  }

  test('friends walk to the meeting point and change floor there', () async {
    final upstairs = repo.friendsOf(code).firstWhere((f) => f.floor == 1);
    final target = Geo.offset(venue.origin, north: 10, east: 10);
    await repo.setMeetingPoint(
      code,
      MeetingPoint(position: target, floor: 0, label: 'Test', setBy: 'Ana'),
    );
    for (var i = 0; i < 150; i++) {
      repo.tick();
    }
    for (final f in repo.friendsOf(code)) {
      if (f.status == FriendStatus.away) continue;
      expect(Geo.distanceMeters(f.position, target), lessThan(3),
          reason: f.name);
    }
    final moved = repo.friendsOf(code).firstWhere((f) => f.id == upstairs.id);
    expect(moved.floor, 0);
  });

  test('"Where are you?" gets a reply naming a place', () async {
    await repo.sendMessage(code,
        fromName: 'Ana', text: QuickMessages.whereAreYou, toId: 'f0');
    final list = await messagesAfter(const Duration(milliseconds: 40));
    expect(list, hasLength(2));
    expect(list[0].isMine, isTrue);
    expect(list[0].toName, repo.friendsOf(code)[0].name);
    expect(list[1].fromId, 'f0');
    expect(list[1].text, matches(RegExp(r'^(At|Near) the .+, \w+ floor$')));
  });

  test('a paused user is mentioned in the reply', () async {
    await repo.setSharing(code, sharing: false);
    await repo.sendMessage(code,
        fromName: 'Ana', text: QuickMessages.whereAreYou, toId: 'f0');
    final list = await messagesAfter(const Duration(milliseconds: 40));
    expect(list.last.text, contains("can't see you"));
  });

  test('away friends do not reply; group messages get up to two', () async {
    await repo.sendMessage(code,
        fromName: 'Ana', text: QuickMessages.onMyWay, toId: 'f2');
    var list = await messagesAfter(const Duration(milliseconds: 40));
    expect(list, hasLength(1));

    await repo.sendMessage(code, fromName: 'Ana', text: QuickMessages.onMyWay);
    list = await messagesAfter(const Duration(milliseconds: 60));
    final replies = list.skip(2).toList();
    expect(replies, hasLength(2));
    expect(replies.every((m) => m.fromId != 'f2'), isTrue);
    expect(list[1].toEveryone, isTrue);
  });

  test('"Stay where you are" makes the friend wait', () async {
    await repo.sendMessage(code,
        fromName: 'Ana', text: QuickMessages.stayPut, toId: 'f0');
    await Future<void>.delayed(const Duration(milliseconds: 40));
    final before = repo.friendsOf(code)[0].position;
    for (var i = 0; i < 30; i++) {
      repo.tick();
    }
    expect(repo.friendsOf(code)[0].position, before);
  });

  test('removed members disappear from the stream', () async {
    final seen = <int>[];
    final sub = repo.watchFriends(code).listen((l) => seen.add(l.length));
    await Future<void>.delayed(Duration.zero);
    final before = repo.friendsOf(code).length;
    await repo.removeMember(code, 'f1');
    await Future<void>.delayed(Duration.zero);
    expect(repo.friendsOf(code).map((f) => f.id), isNot(contains('f1')));
    expect(seen.last, before - 1);
    await sub.cancel();
  });

  test('friends sometimes step outside and come back', () async {
    repo.dispose();
    repo = make(leaveChance: 1);
    var wentOut = false;
    for (var i = 0; i < 400 && !wentOut; i++) {
      repo.tick();
      wentOut = repo
          .friendsOf(code)
          .any((f) => !SimulatedFriendRepository.venueContains(f.position));
    }
    expect(wentOut, isTrue);
  });

  test('a saved group can be restored after a reload', () async {
    final fresh = make();
    addTearDown(fresh.dispose);
    const saved = Group(code: 'ABC234', name: "Ana's group", isOwner: true);
    final g = await fresh.restoreGroup(saved, userName: 'Ana');
    expect(g.code, 'ABC234');
    expect(
        await fresh.joinGroup(code: 'abc234', userName: 'Ben'), isA<Group>());
  });

  test('location updates are recorded only as sent', () async {
    final p = Geo.offset(venue.origin, north: 3);
    await repo.updateMyLocation(code, p);
    expect(repo.lastReportedPosition(code), p);
    expect(repo.isUserSharing(code), isTrue);
  });
}
