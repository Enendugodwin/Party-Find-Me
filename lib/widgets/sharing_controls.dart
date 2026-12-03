// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import 'target_style.dart';

/// "Sharing your location" / "Location hidden until 22:15", tap to change.
class SharingStatusTile extends StatelessWidget {
  const SharingStatusTile({super.key});

  static String describe(AppState state) {
    if (!state.sharingPaused) return 'Sharing your location with the group';
    final until = state.pausedUntil;
    return until == null
        ? 'Location hidden until you turn it back on'
        : 'Location hidden until ${clockTime(until)}';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final paused = state.sharingPaused;
    return Material(
      color: paused ? AppColors.beige.withValues(alpha: 0.5) : AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.outline, width: 1.2),
      ),
      child: ListTile(
        key: const Key('sharingStatus'),
        leading: Icon(
          paused ? Icons.location_off_outlined : Icons.my_location,
          color: paused ? AppColors.outline : AppColors.sageDark,
        ),
        title: Text(describe(state)),
        trailing: Text(paused ? 'Resume' : 'Pause',
            style: const TextStyle(
                color: AppColors.navy, fontWeight: FontWeight.w600)),
        onTap: () => paused ? state.resumeSharing() : showSharingSheet(context),
      ),
    );
  }
}

Future<void> showSharingSheet(BuildContext context) {
  final state = AppScope.read(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.card,
    builder: (sheet) {
      void pick(Duration? d) {
        state.pauseSharing(d);
        Navigator.of(sheet).pop();
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Hide my location',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                  'Friends will see where you were last. You can still see them.'),
            ),
            ListTile(
              key: const Key('pause15'),
              leading: const Icon(Icons.timer_outlined),
              title: const Text('For 15 minutes'),
              onTap: () => pick(const Duration(minutes: 15)),
            ),
            ListTile(
              key: const Key('pause60'),
              leading: const Icon(Icons.timer_outlined),
              title: const Text('For 1 hour'),
              onTap: () => pick(const Duration(hours: 1)),
            ),
            ListTile(
              key: const Key('pauseForever'),
              leading: const Icon(Icons.location_off_outlined),
              title: const Text('Until I turn it back on'),
              onTap: () => pick(null),
            ),
          ],
        ),
      );
    },
  );
}
