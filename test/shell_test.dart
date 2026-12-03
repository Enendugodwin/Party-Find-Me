// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/painters/nav_icon_painter.dart';
import 'package:party_find_me/screens/friend_list_screen.dart';
import 'package:party_find_me/screens/shell_screen.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('tapping a friend targets them and tabs switch', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);

    final friend = app.repo.friendsOf('PARTY1')[1];
    await tester.tap(find.byKey(Key('friend-${friend.id}')));
    await tester.pumpAndSettle();

    expect(find.byType(ShellScreen), findsOneWidget);
    expect(find.text('Finding ${friend.name}'), findsOneWidget);
    expect(find.byKey(const Key('screen-radar')), findsOneWidget);

    for (final mode in FinderMode.values) {
      await tester.tap(find.byKey(Key('tab-${mode.name}')));
      await tester.pumpAndSettle();
      expect(find.byKey(Key('screen-${mode.name}')), findsOneWidget,
          reason: mode.name);
    }

    await tester.tap(find.byKey(const Key('backToFriends')));
    await tester.pumpAndSettle();
    expect(find.byType(FriendListScreen), findsOneWidget);
  });

  testWidgets('heading control turns the simulated compass', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);
    await tester.tap(find.byKey(const Key('friend-f0')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('rotateRight')));
    await tester.pumpAndSettle();
    expect(app.heading.current, 15);
    expect(find.textContaining('Facing 15°'), findsOneWidget);

    await tester.tap(find.byKey(const Key('rotateLeft')));
    await tester.tap(find.byKey(const Key('rotateLeft')));
    await tester.pumpAndSettle();
    expect(app.heading.current, 345);
  });
}
