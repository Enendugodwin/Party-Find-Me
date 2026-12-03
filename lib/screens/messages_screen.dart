// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/target_style.dart';

/// The group's message feed with one-tap replies.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key, this.initialRecipient});

  /// Friend id to message first, or null for everyone.
  final String? initialRecipient;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late String? _to = widget.initialRecipient;
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppScope.read(context);
    _state.messagesOpen = true;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _state.markMessagesRead());
  }

  @override
  void dispose() {
    _state.messagesOpen = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final messages = state.messages;
    // If the chosen friend left, fall back to everyone.
    final to = _to != null && state.friendById(_to) == null ? null : _to;

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: SafeArea(
        child: PhoneWidth(
          child: Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? const Center(
                        child: Text('No messages yet. Say hi below.',
                            style: TextStyle(color: AppColors.sageDark)),
                      )
                    : ListView.builder(
                        key: const Key('messageList'),
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (_, i) => _Bubble(
                          message: messages[messages.length - 1 - i],
                          state: state,
                        ),
                      ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: const BoxDecoration(
                  color: AppColors.card,
                  border: Border(top: BorderSide(color: AppColors.grey)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('To ',
                            style: TextStyle(color: AppColors.sageDark)),
                        DropdownButton<String?>(
                          key: const Key('recipientPicker'),
                          value: to,
                          underline: const SizedBox.shrink(),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Everyone'),
                            ),
                            for (final f in state.friends)
                              DropdownMenuItem<String?>(
                                value: f.id,
                                child: Text(f.name),
                              ),
                          ],
                          onChanged: (v) => setState(() => _to = v),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final text in QuickMessages.all)
                          ActionChip(
                            key: Key('preset-$text'),
                            label: Text(text),
                            onPressed: text == QuickMessages.meetAtPoint &&
                                    state.meetingPoint == null
                                ? null
                                : () => state.sendMessage(text, toId: to),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.state});

  final ChatMessage message;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine;
    final index = mine ? -1 : state.indexOfFriend(message.fromId);
    final caption = mine
        ? 'You to ${message.toEveryone ? 'everyone' : message.toName}'
        : message.fromName;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            crossAxisAlignment:
                mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!mine && index >= 0) ...[
                    CircleAvatar(
                        radius: 5, backgroundColor: FriendPalette.at(index)),
                    const SizedBox(width: 6),
                  ],
                  Text('$caption · ${clockTime(message.sentAt)}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.sageDark)),
                ],
              ),
              const SizedBox(height: 2),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: mine ? AppColors.navy : AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: mine
                      ? null
                      : Border.all(color: AppColors.outline, width: 1),
                ),
                child: Text(
                  message.text,
                  style:
                      TextStyle(color: mine ? Colors.white : AppColors.outline),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
