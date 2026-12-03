import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/models/group.dart';
import 'package:party_find_me/services/friend_repository.dart';
import 'package:party_find_me/services/geo.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';

void main() {
  late SimulatedFriendRepository repo;

  setUp(() {
    repo = SimulatedFriendRepository(
      seed: 7,
      autoTick: false,
      latency: Duration.zero,
    );
  });

  tearDown(() => repo.dispose());

  test('created groups get unique valid codes that can be joined', () async {
    final a = await repo.createGroup(userName: 'Ana');
    final b = await repo.createGroup(userName: 'Ben');
    expect(JoinCode.validate(a.code), isNull);
    expect(a.code, isNot(b.code));
    expect(a.isOwner, isTrue);

    final joined =
        await repo.joinGroup(code: a.code.toLowerCase(), userName: 'Cy');
    expect(joined.code, a.code);
    expect(joined.isOwner, isFalse);
  });

  test('unknown codes are rejected', () async {
    expect(
      () => repo.joinGroup(code: 'ZZZZZZ', userName: 'Ana'),
      throwsA(isA<GroupNotFoundException>()),
    );
  });

  test('demo code works', () async {
    final g = await repo.joinGroup(
        code: SimulatedFriendRepository.demoCode, userName: 'Ana');
    expect(g.code, 'PARTY1');
  });

  test('friends move on each tick and stay inside the venue', () async {
    final emissions = <int>[];
    final sub =
        repo.watchFriends('PARTY1').listen((l) => emissions.add(l.length));
    await Future<void>.delayed(Duration.zero);

    final before = repo.friendsOf('PARTY1');
    for (var i = 0; i < 50; i++) {
      repo.tick();
    }
    final after = repo.friendsOf('PARTY1');
    await Future<void>.delayed(Duration.zero);

    var moved = 0;
    for (var i = 0; i < before.length; i++) {
      final d = Geo.distanceMeters(before[i].position, after[i].position);
      if (d > 0.5) moved++;
      final local = Geo.toLocal(
          SimulatedFriendRepository.venue.origin, after[i].position);
      expect(local.east.abs(),
          lessThan(SimulatedFriendRepository.venue.halfWidth));
      expect(local.north.abs(),
          lessThan(SimulatedFriendRepository.venue.halfHeight));
    }
    expect(moved, greaterThan(0));
    // Initial snapshot plus one emission per tick.
    expect(emissions.length, 51);
    await sub.cancel();
  });
}
