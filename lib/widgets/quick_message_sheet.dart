// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../screens/messages_screen.dart';
import '../state/app_scope.dart';
import '../theme/app_colors.dart';

/// One-tap messages to [toId] (a friend) or, when null, the whole group.
Future<void> showQuickMessageSheet(BuildContext context, {String? toId}) {
  final state = AppScope.read(context);
  final toName = toId == null ? 'everyone' : state.friendById(toId)?.name;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.card,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Message $toName',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            for (final text in QuickMessages.all)
              ListTile(
                key: Key('quick-$text'),
                leading: const Icon(Icons.chat_bubble_outline),
                title: Text(text),
                enabled: text != QuickMessages.meetAtPoint ||
                    state.meetingPoint != null,
                onTap: () {
                  state.sendMessage(text, toId: toId);
                  Navigator.of(sheet).pop();
                  messenger.showSnackBar(SnackBar(
                    content: Text('Sent to $toName'),
                    behavior: SnackBarBehavior.floating,
                  ));
                },
              ),
            const Divider(height: 1),
            ListTile(
              key: const Key('openMessagesFromSheet'),
              leading: const Icon(Icons.forum_outlined),
              title: const Text('Open messages'),
              onTap: () {
                Navigator.of(sheet).pop();
                navigator.push(MaterialPageRoute<void>(
                  builder: (_) => MessagesScreen(initialRecipient: toId),
                ));
              },
            ),
          ],
        ),
      ),
    ),
  );
}
