// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:party_find_me/models/chat_message.dart';
import 'package:party_find_me/models/group.dart';
import 'package:party_find_me/screens/friend_list_screen.dart';
import 'package:party_find_me/screens/group_details_screen.dart';
import 'package:party_find_me/screens/messages_screen.dart';
import 'package:party_find_me/services/geo.dart';
import 'package:party_find_me/services/session_store.dart';

import 'test_helpers.dart';

void main() {
  Future<void> openGroupPage(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('openGroup')));
    await tester.pumpAndSettle();
    expect(find.byType(GroupDetailsScreen), findsOneWidget);
  }

  Future<void> scrollGroupPageTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(target, 200,
        scrollable: find
            .descendant(
                of: find.byKey(const Key('groupDetailsList')),
                matching: find.byType(Scrollable))
            .first);
    await tester.pumpAndSettle();
  }

  testWidgets('remember me: a saved session opens straight to the friends',
      (tester) async {
    final app = TestApp(
      saved: const SavedSession(
        userName: 'Ana',
        group: Group(code: 'PARTY1', name: 'Group PARTY1', isOwner: false),
      ),
    );
    await app.pump(tester);
    expect(find.byType(FriendListScreen), findsOneWidget);
    expect(find.byKey(const Key('friend-f0')), findsOneWidget);
  });

  testWidgets('signing in and joining is saved for next time', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);
    expect(app.store.saved!.userName, 'Ana');
    expect(app.store.saved!.group!.code, 'PARTY1');
  });

  testWidgets('invite link fills in the code', (tester) async {
    final app = TestApp(uri: Uri.parse('http://localhost:5055/?join=party1'));
    await app.pump(tester);
    await signIn(tester);
    expect(find.byKey(const Key('inviteBanner')), findsOneWidget);
    expect(find.text("You've been invited to group PARTY1"), findsOneWidget);
    final field = tester.widget<TextField>(find.byKey(const Key('codeField')));
    expect(field.controller!.text, 'PARTY1');

    await tester.tap(find.byKey(const Key('joinGroupButton')));
    await tester.pumpAndSettle();
    expect(find.byType(FriendListScreen), findsOneWidget);
  });

  testWidgets('quick message from the finder, reply pops up and counts',
      (tester) async {
    final app = TestApp();
    await openShell(tester, app);
    final maya = app.repo.friendsOf('PARTY1')[0].name;

    await tester.tap(find.byKey(const Key('shellMessage')));
    await tester.pumpAndSettle();
    expect(find.text('Message $maya'), findsOneWidget);
    await tester
        .tap(find.byKey(const Key('quick-${QuickMessages.whereAreYou}')));
    await tester.pumpAndSettle();
    expect(find.text('Sent to $maya'), findsOneWidget);

    await clearSnackBars(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.textContaining('$maya: '), findsOneWidget);

    await tester.tap(find.byKey(const Key('backToFriends')));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byKey(const Key('unreadBadge')), matching: find.text('1')),
        findsOneWidget);
  });

  testWidgets('messages screen sends presets and marks replies read',
      (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);
    final state = stateOf(tester);

    await tester.tap(find.byKey(const Key('openMessages')));
    await tester.pumpAndSettle();
    expect(find.byType(MessagesScreen), findsOneWidget);
    expect(find.text('No messages yet. Say hi below.'), findsOneWidget);

    // No meeting point yet, so that preset is disabled.
    final meet = tester.widget<ActionChip>(
        find.byKey(const Key('preset-${QuickMessages.meetAtPoint}')));
    expect(meet.onPressed, isNull);

    await tester.tap(find.byKey(const Key('preset-${QuickMessages.onMyWay}')));
    await tester.pumpAndSettle();
    expect(find.text('On my way'), findsWidgets);
    expect(find.textContaining('You to everyone'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(state.messages.length, greaterThan(1));
    expect(state.unreadCount, 0);
    expect(find.byKey(const Key('noticeSnackBar')), findsNothing);
  });

  testWidgets('pause sharing for 15 minutes, then it resumes', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);
    final state = stateOf(tester);

    expect(find.text('Sharing your location with the group'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sharingStatus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pause15')));
    await tester.pumpAndSettle();
    expect(state.sharingPaused, isTrue);
    expect(find.textContaining('Location hidden until'), findsOneWidget);
    expect(app.repo.isUserSharing('PARTY1'), isFalse);

    await tester.pump(const Duration(minutes: 15, seconds: 1));
    await tester.pumpAndSettle();
    expect(state.sharingPaused, isFalse);
    expect(find.text('Your location is visible to the group again'),
        findsOneWidget);
    expect(app.repo.isUserSharing('PARTY1'), isTrue);
  });

  testWidgets('a nearby friend shows an alert', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);
    final state = stateOf(tester);
    final f = state.friends[1];

    app.repo
        .moveFriendTo('PARTY1', f.id, Geo.offset(state.userPosition, east: 4));
    await tester.pumpAndSettle();
    expect(find.text('${f.name} is nearby (4 m)'), findsOneWidget);
  });

  testWidgets('organiser can remove a member; alert settings are saved',
      (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await signIn(tester);
    await tester.tap(find.byKey(const Key('createGroupButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('continueToFriendsButton')));
    await tester.pumpAndSettle();
    final state = stateOf(tester);
    await openGroupPage(tester);
    expect(find.textContaining('?join=${state.group!.code}'), findsOneWidget);

    await tester.tap(find.byKey(const Key('alertRadius-25')));
    await tester.pumpAndSettle();
    expect(state.alerts.nearbyRadius, 25);
    expect(app.store.saved!.alerts.nearbyRadius, 25);

    final name = state.friendById('f1')!.name;
    await scrollGroupPageTo(tester, find.byKey(const Key('remove-f1')));
    await tester.tap(find.byKey(const Key('remove-f1')));
    await tester.pumpAndSettle();
    expect(find.text('Remove $name?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmRemove')));
    await tester.pumpAndSettle();
    expect(state.friendById('f1'), isNull);
    expect(find.byKey(const Key('member-f1')), findsNothing);
  });

  testWidgets('on Android (no web address) only the code is offered',
      (tester) async {
    final app = TestApp(uri: Uri.parse('file:///'));
    await app.pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);
    await openGroupPage(tester);
    expect(find.byKey(const Key('copyCode')), findsOneWidget);
    expect(find.byKey(const Key('copyInvite')), findsNothing);
    expect(find.textContaining('file:'), findsNothing);
    expect(find.text('Friends join by typing this code on the group screen.'),
        findsOneWidget);
  });

  testWidgets('members who are not the organiser cannot remove anyone',
      (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);
    await openGroupPage(tester);
    await scrollGroupPageTo(
        tester, find.text('Only the organiser can remove members.'));
    expect(find.byKey(const Key('remove-f1')), findsNothing);
  });

  testWidgets('meeting point card opens the finder for it', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await signIn(tester);
    await joinDemoGroup(tester);
    final state = stateOf(tester);
    await state.setMeetingAtPoi(state.venue!.poiById('bar')!);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('meetingCard')), findsOneWidget);
    expect(find.text('Meeting point: Main bar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('meetingCard')));
    await tester.pumpAndSettle();
    expect(find.text('Going to the meeting point'), findsOneWidget);
    expect(find.byKey(const Key('radarChip-meeting')), findsOneWidget);

    await openTab(tester, 'find');
    expect(find.textContaining('The meeting point is'), findsOneWidget);
  });
}
