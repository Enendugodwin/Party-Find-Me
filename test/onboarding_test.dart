// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/screens/friend_list_screen.dart';
import 'package:party_find_me/screens/group_screen.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('empty name shows an error and stays on welcome', (tester) async {
    await TestApp().pump(tester);
    await tester.tap(find.byKey(const Key('continueButton')));
    await tester.pumpAndSettle();
    expect(
        find.text('Enter your name so friends can find you'), findsOneWidget);
    expect(find.byType(GroupScreen), findsNothing);
  });

  testWidgets('bad and unknown codes show errors', (tester) async {
    await TestApp().pump(tester);
    await signIn(tester);
    expect(find.text('Hi, Ana'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('codeField')), 'AB');
    await tester.tap(find.byKey(const Key('joinGroupButton')));
    await tester.pumpAndSettle();
    expect(find.text('Codes are exactly 6 characters'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('codeField')), 'ZZZZZZ');
    await tester.tap(find.byKey(const Key('joinGroupButton')));
    await tester.pumpAndSettle();
    expect(find.text('No group found with code ZZZZZZ'), findsOneWidget);
    expect(find.byType(FriendListScreen), findsNothing);
  });

  testWidgets('joining the demo group opens the friend list', (tester) async {
    await TestApp().pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);
    expect(find.byType(FriendListScreen), findsOneWidget);
  });

  testWidgets('creating a group shows its code first', (tester) async {
    await TestApp().pump(tester);
    await signIn(tester);
    await tester.tap(find.byKey(const Key('createGroupButton')));
    await tester.pumpAndSettle();

    expect(find.byType(GroupCreatedScreen), findsOneWidget);
    final code =
        tester.widget<SelectableText>(find.byKey(const Key('groupCode'))).data!;
    expect(code.length, 6);

    await tester.tap(find.byKey(const Key('continueToFriendsButton')));
    await tester.pumpAndSettle();
    expect(find.byType(FriendListScreen), findsOneWidget);
  });
}
