// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../painters/nav_icon_painter.dart';
import '../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../widgets/heading_control.dart';
import '../widgets/quick_message_sheet.dart';
import '../widgets/target_style.dart';
import 'find_screen.dart';
import 'map_screen.dart';
import 'radar_screen.dart';

/// The finding modes (Map, Radar, Find), all guiding you to the current
/// target.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key, this.initialMode = FinderMode.radar});

  final FinderMode initialMode;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  late FinderMode _mode = widget.initialMode;

  Widget _body(FinderMode mode) {
    switch (mode) {
      case FinderMode.radar:
        return const RadarScreen();
      case FinderMode.map:
        return const MapScreen();
      case FinderMode.find:
        return const FindScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final target = state.target;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('backToFriends'),
          tooltip: 'Friends',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: target == null
            ? const Text('Pick a friend')
            : Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: colorForTarget(state, target),
                      shape: target.isMeetingPoint
                          ? BoxShape.rectangle
                          : BoxShape.circle,
                      border: Border.all(color: AppColors.outline),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(findingTitle(target),
                        key: const Key('shellTitle'),
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
        actions: [
          IconButton(
            key: const Key('shellMessage'),
            tooltip: target == null || target.isMeetingPoint
                ? 'Message the group'
                : 'Message ${target.name}',
            onPressed: () => showQuickMessageSheet(
              context,
              toId: target == null || target.isMeetingPoint ? null : target.id,
            ),
            icon: const Icon(Icons.chat_bubble_outline),
          ),
        ],
      ),
      body: target == null
          ? const Center(
              child: Text('Nothing to find. They left the group, or the '
                  'meeting point was removed.'))
          : _body(_mode),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HeadingControl(),
          _FinderNavBar(
            selected: _mode,
            onSelected: (m) => setState(() => _mode = m),
          ),
        ],
      ),
    );
  }
}

class _FinderNavBar extends StatelessWidget {
  const _FinderNavBar({required this.selected, required this.onSelected});

  final FinderMode selected;
  final ValueChanged<FinderMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.outline, width: 1.2)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final mode in FinderMode.values)
              Expanded(
                child: InkWell(
                  key: Key('tab-${mode.name}'),
                  onTap: () => onSelected(mode),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomPaint(
                          size: const Size(28, 28),
                          painter: NavIconPainter(
                            mode,
                            mode == selected
                                ? AppColors.navy
                                : AppColors.outline.withValues(alpha: 0.55),
                            accent: mode == selected
                                ? AppColors.sage
                                : AppColors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mode.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: mode == selected
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: mode == selected
                                ? AppColors.navy
                                : AppColors.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
