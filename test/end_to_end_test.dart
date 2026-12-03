// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/screens/friend_list_screen.dart';
import 'package:party_find_me/screens/group_screen.dart';
import 'package:party_find_me/screens/welcome_screen.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('login, create group, find a friend in all five modes, leave',
      (tester) async {
    final app = TestApp();
    await app.pump(tester);
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await signIn(tester, 'Jordan');
    await tester.tap(find.byKey(const Key('createGroupButton')));
    await tester.pumpAndSettle();
    final code =
        tester.widget<SelectableText>(find.byKey(const Key('groupCode'))).data!;
    await tester.tap(find.byKey(const Key('continueToFriendsButton')));
    await tester.pumpAndSettle();
    expect(find.byType(FriendListScreen), findsOneWidget);
    expect(find.textContaining('Code $code'), findsOneWidget);

    // Friends move while we look at the list.
    final state = stateOf(tester);
    final before = state.friends.first.position;
    app.repo.tick();
    await tester.pumpAndSettle();
    expect(state.friends.first.position, isNot(before));

    await tester.tap(find.byKey(const Key('friend-f1')));
    await tester.pumpAndSettle();
    final friend = state.selectedFriend!;
    expect(find.text('Finding ${friend.name}'), findsOneWidget);
    // 20 m apart along the hallway, friend to the east.
    await placeOnHallway(tester, app, friendId: 'f1', friendX: 12, userX: -8);

    expect(find.byKey(const Key('radarCanvas')), findsOneWidget);

    await openTab(tester, 'find');
    expect(find.byKey(const Key('directionArrow')), findsOneWidget);
    expect(find.text('Turn right 90°'), findsOneWidget);

    await openTab(tester, 'map');
    expect(tester.widget<Text>(find.byKey(const Key('routeDistance'))).data,
        '20 m');
    expect(find.byKey(const Key('venueMap')), findsOneWidget);

    await openTab(tester, 'find');
    for (var i = 0; i < 8; i++) {
      final button =
          tester.widget<FilledButton>(find.byKey(const Key('walkButton')));
      if (button.onPressed == null) break;
      await tester.tap(find.byKey(const Key('walkButton')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('proximityFound')), findsOneWidget);

    await tester.tap(find.byKey(const Key('backToFriends')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openGroup')));
    await tester.pumpAndSettle();
    await clearSnackBars(tester);
    await tester.scrollUntilVisible(
        find.byKey(const Key('leaveGroupButton')), 200,
        scrollable: find
            .descendant(
                of: find.byKey(const Key('groupDetailsList')),
                matching: find.byType(Scrollable))
            .first);
    await tester.tap(find.byKey(const Key('leaveGroupButton')));
    await tester.pumpAndSettle();
    expect(find.byType(GroupScreen), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });
}
