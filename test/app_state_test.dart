import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/services/geo.dart';
import 'package:party_find_me/services/heading_source.dart';
import 'package:party_find_me/services/simulated_friend_repository.dart';
import 'package:party_find_me/state/app_state.dart';

void main() {
  late AppState state;
  late SimulatedFriendRepository repo;

  setUp(() {
    repo = SimulatedFriendRepository(
        seed: 3, autoTick: false, latency: Duration.zero);
    state = AppState(repository: repo, headingSource: SimulatedHeadingSource());
  });

  tearDown(() => state.dispose());

  Future<void> joinDemo() async {
    expect(state.signIn('Ana'), isNull);
    expect(await state.joinGroup('party1'), isTrue);
    await Future<void>.delayed(Duration.zero);
  }

  test('name validation', () {
    expect(AppState.validateName(''), isNotNull);
    expect(AppState.validateName(' a '), isNotNull);
    expect(AppState.validateName('Ana'), isNull);
    expect(state.signIn('   '), isNotNull);
    expect(state.userName, isNull);
  });

  test('join with unknown code sets an error', () async {
    state.signIn('Ana');
    expect(await state.joinGroup('ZZZZZZ'), isFalse);
    expect(state.error, contains('ZZZZZZ'));
    expect(state.group, isNull);
  });

  test('selecting a friend exposes distance and relative bearing', () async {
    await joinDemo();
    expect(state.friends, isNotEmpty);

    final friend = state.friends.first;
    // Put the user 20 m due south of the friend: friend bearing is north.
    state.setUserPosition(Geo.offset(friend.position, north: -20));

    state.selectFriend(friend.id);
    expect(state.selectedFriend?.id, friend.id);
    expect(state.selectedDistance, closeTo(20, 0.05));
    expect(state.selectedBearing, anyOf(closeTo(0, 0.1), closeTo(360, 0.1)));
    // Progress is measured along the walking route, which is never shorter.
    expect(state.routeStartDistance, greaterThanOrEqualTo(19.95));
    expect(state.routeStartDistance, state.route!.length);

    state.setHeading(90); // facing east, friend is to the left
    await Future<void>.delayed(Duration.zero);
    expect(state.heading, 90);
    expect(state.selectedRelativeBearing, closeTo(-90, 0.1));

    state.setHeading(0);
    await Future<void>.delayed(Duration.zero);
    expect(state.selectedRelativeBearing!.abs(), lessThan(0.1));
  });

  test('walking follows the route and shortens it', () async {
    await joinDemo();
    const venue = SimulatedFriendRepository.venue;
    // Both on the main hallway, 12 m apart.
    repo.moveFriendTo(
        'PARTY1', 'f0', Geo.offset(venue.origin, north: -22, east: 12),
        floor: 0);
    await Future<void>.delayed(Duration.zero);
    state.setUserPosition(Geo.offset(venue.origin, north: -22, east: 0));
    state.selectFriend('f0');
    expect(state.walkingDistance, closeTo(12, 0.05));
    state.walkTowardTarget(5);
    expect(state.selectedDistance, closeTo(7, 0.05));
    expect(state.walkingDistance, closeTo(7, 0.05));
  });

  test('walking a route that goes upstairs changes your floor', () async {
    await joinDemo();
    const venue = SimulatedFriendRepository.venue;
    repo.moveFriendTo(
        'PARTY1', 'f1', Geo.offset(venue.origin, north: 22, east: -32),
        floor: 1);
    await Future<void>.delayed(Duration.zero);
    state.setUserPosition(Geo.offset(venue.origin, north: 30, east: -45),
        floor: 0);
    state.selectFriend('f1');
    expect(state.userFloor, 0);
    state.walkTowardTarget(30);
    expect(state.userFloor, 1);
  });

  test('friend updates flow into state', () async {
    await joinDemo();
    final before = state.friends.first.position;
    for (var i = 0; i < 5; i++) {
      repo.tick();
    }
    await Future<void>.delayed(Duration.zero);
    expect(state.friends.first.position, isNot(before));
  });
}
