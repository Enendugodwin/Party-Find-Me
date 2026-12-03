// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: deprecated_member_use
import 'package:flutter/services.dart';

import '../models/alert_settings.dart';
import '../models/friend.dart';
import '../services/geo.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/sharing_controls.dart';

/// Members, invites, location sharing and alert settings for the group.
class GroupDetailsScreen extends StatelessWidget {
  const GroupDetailsScreen({super.key, this.baseUri});

  /// Page address, used for `?join=CODE` invite links. Defaults to
  /// [Uri.base]: the page address on web, a file address on Android.
  final Uri? baseUri;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final group = state.group;
    if (group == null) return const Scaffold();
    final base = baseUri;
    final link = base != null
        ? AppState.inviteLinkFor(base, group.code)
        : state.inviteLink;

    return Scaffold(
      appBar: AppBar(title: Text(group.name)),
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            key: const Key('groupDetailsList'),
            padding: const EdgeInsets.all(16),
            children: [
              const _Heading('Invite friends'),
              Text('Group code',
                  style: TextStyle(
                      color: AppColors.outline.withValues(alpha: 0.7))),
              SelectableText(
                group.code,
                key: const Key('detailsGroupCode'),
                style: const TextStyle(
                  fontSize: 32,
                  letterSpacing: 8,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('copyCode'),
                      onPressed: () =>
                          _copy(context, group.code, 'Code copied'),
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy code'),
                    ),
                  ),
                  if (link != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('copyInvite'),
                        onPressed: () =>
                            _copy(context, link, 'Invite link copied'),
                        icon: const Icon(Icons.link),
                        label: const Text('Copy link'),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                  link ??
                      'Friends join by typing this code on the group screen.',
                  key: const Key('inviteLink'),
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.sageDark)),
              const _Heading('Your location'),
              const SharingStatusTile(),
              const _Heading('Alerts'),
              const _AlertSettingsSection(),
              _Heading('Members (${state.friends.length + 1})'),
              _MemberTile(
                key: const Key('member-me'),
                name: '${state.userName} (you)',
                subtitle: [
                  if (group.isOwner) 'Organiser',
                  state.sharingPaused ? 'Location hidden' : 'Sharing location',
                ].join(' · '),
                color: AppColors.sageDark,
              ),
              for (var i = 0; i < state.friends.length; i++)
                _MemberTile(
                  key: Key('member-${state.friends[i].id}'),
                  name: state.friends[i].name,
                  subtitle: _friendSubtitle(state, state.friends[i]),
                  color: FriendPalette.at(i),
                  onRemove: state.canRemoveMembers
                      ? () => _confirmRemove(context, state.friends[i])
                      : null,
                  removeKey: Key('remove-${state.friends[i].id}'),
                ),
              if (!state.canRemoveMembers)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text('Only the organiser can remove members.',
                      style:
                          TextStyle(fontSize: 12, color: AppColors.sageDark)),
                ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                key: const Key('leaveGroupButton'),
                onPressed: () {
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  state.leaveGroup();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Leave group'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _friendSubtitle(AppState state, Friend f) {
    final venue = state.venue;
    if (!state.isInVenue(f)) return 'Outside the venue';
    final where = venue == null ? '' : ' · ${venue.floorName(f.floor)}';
    final status = f.status == FriendStatus.online ? 'Live' : 'Away';
    return '$status · ${Geo.formatDistance(state.distanceTo(f))} away$where';
  }

  static void _copy(BuildContext context, String text, String done) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(done), behavior: SnackBarBehavior.floating),
    );
  }

  static Future<void> _confirmRemove(BuildContext context, Friend f) async {
    final state = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Remove ${f.name}?'),
        content: Text(
            '${f.name} will stop seeing the group and you will stop seeing them.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirmRemove'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) await state.removeMember(f.id);
  }
}

class _AlertSettingsSection extends StatelessWidget {
  const _AlertSettingsSection();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final a = state.alerts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Tell me when a friend is within',
            style: TextStyle(color: AppColors.outline)),
        const SizedBox(height: 6),
        SegmentedButton<double?>(
          segments: [
            for (final r in AlertSettings.radiusOptions)
              ButtonSegment<double?>(
                value: r,
                label: Text(r == null ? 'Off' : '${r.round()} m',
                    key: Key('alertRadius-${r?.round() ?? 'off'}')),
              ),
          ],
          selected: {a.nearbyRadius},
          showSelectedIcon: false,
          onSelectionChanged: (s) =>
              state.updateAlerts(a.copyWith(nearbyRadius: s.first)),
        ),
        SwitchListTile(
          key: const Key('alertLeftVenue'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Someone leaves or comes back to the venue'),
          value: a.leftVenue,
          onChanged: (v) => state.updateAlerts(a.copyWith(leftVenue: v)),
        ),
        SwitchListTile(
          key: const Key('alertMeeting'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Someone reaches the meeting point'),
          value: a.meetingArrival,
          onChanged: (v) => state.updateAlerts(a.copyWith(meetingArrival: v)),
        ),
      ],
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    super.key,
    required this.name,
    required this.subtitle,
    required this.color,
    this.onRemove,
    this.removeKey,
  });

  final String name;
  final String subtitle;
  final Color color;
  final VoidCallback? onRemove;
  final Key? removeKey;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color,
        child: Text(name[0],
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: AppColors.outline)),
      ),
      title: Text(name),
      subtitle: Text(subtitle),
      trailing: onRemove == null
          ? null
          : IconButton(
              key: removeKey,
              tooltip: 'Remove from group',
              onPressed: onRemove,
              icon: const Icon(Icons.person_remove_outlined),
            ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 8),
      child: Text(text,
          style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.outline)),
    );
  }
}
