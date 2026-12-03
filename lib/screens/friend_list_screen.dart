// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/friend.dart';
import '../services/geo.dart';
import '../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/sharing_controls.dart';
import 'group_details_screen.dart';
import 'messages_screen.dart';
import 'shell_screen.dart';

class FriendListScreen extends StatelessWidget {
  const FriendListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final group = state.group!;
    final friends = state.friends;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(group.name),
            Text(
              'Code ${group.code}  ·  ${state.venue?.name ?? ''}',
              key: const Key('groupCodeLabel'),
              style: const TextStyle(fontSize: 13, color: AppColors.sageDark),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('openMessages'),
            tooltip: 'Messages',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MessagesScreen()),
            ),
            icon: Badge(
              key: const Key('unreadBadge'),
              isLabelVisible: state.unreadCount > 0,
              label: Text('${state.unreadCount}'),
              child: const Icon(Icons.forum_outlined),
            ),
          ),
          IconButton(
            key: const Key('openGroup'),
            tooltip: 'Group and settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const GroupDetailsScreen()),
            ),
            icon: const Icon(Icons.group_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SharingStatusTile(),
              const SizedBox(height: 10),
              if (state.meetingPoint != null) const _MeetingCard(),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 8, 4, 12),
                child: Text(
                  'Who are you looking for?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.outline,
                  ),
                ),
              ),
              if (friends.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Waiting for friends to join...')),
                ),
              for (var i = 0; i < friends.length; i++)
                _FriendTile(friend: friends[i], index: i),
            ],
          ),
        ),
      ),
    );
  }
}

class _MeetingCard extends StatelessWidget {
  const _MeetingCard();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final m = state.meetingPoint!;
    final venue = state.venue;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: AppColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          key: const Key('meetingCard'),
          leading: const Icon(Icons.flag, color: Colors.white),
          title: Text('Meeting point: ${m.label}',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600)),
          subtitle: Text(
            '${Geo.formatDistance(state.distanceToPoint(m.position))} away'
            '${venue == null ? '' : ' · ${venue.floorName(m.floor)}'}'
            ' · set by ${m.setBy}',
            style: const TextStyle(color: Colors.white70),
          ),
          trailing: const Icon(Icons.chevron_right, color: Colors.white),
          onTap: () {
            state.targetMeetingPoint();
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ShellScreen()),
            );
          },
        ),
      ),
    );
  }
}

class _FriendTile extends StatelessWidget {
  const _FriendTile({required this.friend, required this.index});

  final Friend friend;
  final int index;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final venue = state.venue;
    final online = friend.status == FriendStatus.online;
    final inside = state.isInVenue(friend);
    final floorName = venue?.floorName(friend.floor) ?? 'Floor ${friend.floor}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.outline, width: 1.2),
        ),
        child: ListTile(
          key: Key('friend-${friend.id}'),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: FriendPalette.at(index),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.outline, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
              friend.name[0],
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.outline,
              ),
            ),
          ),
          title: Text(friend.name,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(
            inside
                ? '${Geo.formatDistance(state.distanceTo(friend))} away  ·  $floorName'
                : 'Outside the venue · ${Geo.formatDistance(state.distanceTo(friend))} away',
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: online ? AppColors.sageDark : AppColors.grey,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(online ? 'Live' : 'Away',
                  style: const TextStyle(color: AppColors.sageDark)),
              const Icon(Icons.chevron_right),
            ],
          ),
          onTap: () {
            state.selectFriend(friend.id);
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ShellScreen()),
            );
          },
        ),
      ),
    );
  }
}
