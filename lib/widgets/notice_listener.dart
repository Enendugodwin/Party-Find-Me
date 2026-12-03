import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/app_notice.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';

/// Shows each [AppNotice] as a snack bar, on whatever screen is open.
class NoticeListener extends StatefulWidget {
  const NoticeListener({
    super.key,
    required this.state,
    required this.messengerKey,
    required this.child,
  });

  final AppState state;
  final GlobalKey<ScaffoldMessengerState> messengerKey;
  final Widget child;

  @override
  State<NoticeListener> createState() => _NoticeListenerState();
}

class _NoticeListenerState extends State<NoticeListener> {
  StreamSubscription<AppNotice>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.state.notices.listen(_show);
  }

  void _show(AppNotice n) {
    final messenger = widget.messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        key: const Key('noticeSnackBar'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.outline,
        content: Row(
          children: [
            Icon(_icon(n.kind), color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(n.text)),
          ],
        ),
      ));
  }

  IconData _icon(NoticeKind kind) => switch (kind) {
        NoticeKind.nearby => Icons.near_me,
        NoticeKind.leftVenue => Icons.logout,
        NoticeKind.backInVenue => Icons.login,
        NoticeKind.meetingArrival => Icons.flag,
        NoticeKind.message => Icons.chat_bubble_outline,
        NoticeKind.sharing => Icons.my_location,
      };

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
