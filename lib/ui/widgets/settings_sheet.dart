import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../engine/simulation_controller.dart';

Future<void> showSettingsSheet(
  BuildContext context,
  SimulationController controller,
) {
  final palette = Theme.of(context).extension<LifePalette>()!;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: palette.surface,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            0,
            Space.md,
            Space.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '设置',
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: Space.md),
              ValueListenableBuilder<double>(
                valueListenable: controller.speed,
                builder: (context, speed, _) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('速度'),
                          Text(
                            '${speed.round()} gen/s',
                            style: TextStyle(color: palette.muted),
                          ),
                        ],
                      ),
                      Slider(
                        value: speed,
                        min: 1,
                        max: 60,
                        divisions: 59,
                        label: '${speed.round()} gen/s',
                        onChanged: controller.setSpeed,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: Space.sm),
              const Text('网格尺寸'),
              const SizedBox(height: Space.sm),
              ValueListenableBuilder<int>(
                valueListenable: controller.size,
                builder: (context, size, _) {
                  return SegmentedButton<int>(
                    segments: const [
                      ButtonSegment<int>(value: 60, label: Text('60 × 60')),
                      ButtonSegment<int>(value: 90, label: Text('90 × 90')),
                      ButtonSegment<int>(value: 120, label: Text('120 × 120')),
                    ],
                    selected: {size},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) {
                      controller.resize(selection.first);
                    },
                  );
                },
              ),
              const SizedBox(height: Space.xs),
              Text(
                '切换尺寸会重新生成随机局面。',
                style: TextStyle(color: palette.muted, fontSize: 12),
              ),
              const SizedBox(height: Space.sm),
              ValueListenableBuilder<bool>(
                valueListenable: controller.wrap,
                builder: (context, wrap, _) {
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('边界环绕'),
                    subtitle: Text(
                      '开启后上下左右相连，像环面一样。',
                      style: TextStyle(color: palette.muted, fontSize: 12),
                    ),
                    value: wrap,
                    onChanged: controller.setWrap,
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
