// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: deprecated_member_use
import 'package:flutter/services.dart';

import '../models/group.dart';
import '../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/phone_card.dart';

/// Create a new group or join one with a code.
class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key});

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  final _code = TextEditingController();
  String? _codeError;

  @override
  void initState() {
    super.initState();
    final invite = AppScope.read(context).pendingJoinCode;
    if (invite != null) _code.text = invite;
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    final error = JoinCode.validate(_code.text);
    setState(() => _codeError = error);
    if (error != null) return;
    await AppScope.read(context).joinGroup(_code.text);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final busy = state.busy;

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${state.userName}'),
        actions: [
          TextButton(
            onPressed: busy ? null : state.signOut,
            child: const Text('Sign out'),
          ),
        ],
      ),
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Get your group together',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.outline,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Everyone in a group can see each other at the venue.',
                style: TextStyle(color: AppColors.sageDark),
              ),
              if (state.pendingJoinCode != null) ...[
                const SizedBox(height: 16),
                Material(
                  color: AppColors.beige.withValues(alpha: 0.6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.outline),
                  ),
                  child: ListTile(
                    key: const Key('inviteBanner'),
                    leading: const Icon(Icons.mail_outline),
                    title: Text(
                        "You've been invited to group ${state.pendingJoinCode}"),
                    subtitle: const Text('The code is filled in below.'),
                    trailing: IconButton(
                      tooltip: 'Dismiss',
                      onPressed: state.clearPendingJoin,
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              PhoneCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _CardTitle(
                        icon: Icons.group_add_outlined,
                        title: 'Start a group',
                        subtitle: 'Get a code to share with friends.',
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        key: const Key('createGroupButton'),
                        onPressed: busy ? null : state.createGroup,
                        child: const Text('Create group'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              PhoneCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _CardTitle(
                        icon: Icons.qr_code_2,
                        title: 'Join a group',
                        subtitle: 'Enter the 6-character code. '
                            'Demo code: PARTY1',
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('codeField'),
                        controller: _code,
                        enabled: !busy,
                        maxLength: JoinCode.length,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp('[A-Za-z0-9]')),
                          const _UpperCaseFormatter(),
                        ],
                        onSubmitted: (_) => _join(),
                        style: const TextStyle(
                          fontSize: 20,
                          letterSpacing: 6,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Group code',
                          counterText: '',
                          errorText: _codeError ?? state.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const Key('joinGroupButton'),
                        onPressed: busy ? null : _join,
                        child: const Text('Join group'),
                      ),
                    ],
                  ),
                ),
              ),
              if (busy) ...[
                const SizedBox(height: 24),
                const Center(child: CircularProgressIndicator()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown once to the person who created the group.
class GroupCreatedScreen extends StatelessWidget {
  const GroupCreatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final code = state.group!.code;

    return Scaffold(
      appBar: AppBar(title: const Text('Group created')),
      body: SafeArea(
        child: PhoneWidth(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Share this code with your friends',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: AppColors.outline),
              ),
              const SizedBox(height: 24),
              PhoneCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: SelectableText(
                    code,
                    key: const Key('groupCode'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 44,
                      letterSpacing: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Code copied')),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copy code'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('continueToFriendsButton'),
                onPressed: state.acknowledgeGroupCode,
                child: const Text('Continue to friends'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.sageDark, size: 30),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.outline)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: AppColors.sageDark)),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpperCaseFormatter extends TextInputFormatter {
  const _UpperCaseFormatter();

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
