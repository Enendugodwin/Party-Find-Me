// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../services/geo.dart';
import '../state/app_scope.dart';
import '../theme/app_colors.dart';

/// Simulated compass: browsers and the simulation have no heading sensor, so
/// the user sets the direction they are facing. A single slim row by default
/// (turn left, reading, turn right); tapping the reading opens a slider.
class HeadingControl extends StatefulWidget {
  const HeadingControl({super.key});

  @override
  State<HeadingControl> createState() => _HeadingControlState();
}

class _HeadingControlState extends State<HeadingControl> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ValueListenableBuilder<double>(
      valueListenable: state.headingChanges,
      builder: (context, heading, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(top: BorderSide(color: AppColors.grey)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('rotateLeft'),
                    tooltip: 'Turn left 15°',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => state.setHeading(state.heading - 15),
                    icon: const Icon(Icons.rotate_left),
                  ),
                  Expanded(
                    child: InkWell(
                      key: const Key('compassToggle'),
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.explore_outlined,
                                size: 18, color: AppColors.sageDark),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Facing ${heading.round()}° '
                                '${Geo.cardinal(heading)}'
                                '${state.headingIsSimulated ? ' · simulated' : ''}',
                                key: const Key('headingReadout'),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13, color: AppColors.outline),
                              ),
                            ),
                            Icon(
                              _expanded ? Icons.expand_more : Icons.expand_less,
                              size: 18,
                              color: AppColors.sageDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('rotateRight'),
                    tooltip: 'Turn right 15°',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => state.setHeading(state.heading + 15),
                    icon: const Icon(Icons.rotate_right),
                  ),
                ],
              ),
              if (_expanded)
                Slider(
                  key: const Key('headingSlider'),
                  min: 0,
                  max: 359,
                  value: heading.clamp(0, 359).toDouble(),
                  onChanged: state.setHeading,
                ),
            ],
          ),
        );
      },
    );
  }
}
