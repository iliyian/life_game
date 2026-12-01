import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../engine/simulation_controller.dart';

class StatsBar extends StatelessWidget {
  const StatsBar({
    super.key,
    required this.controller,
    required this.isDark,
    required this.onToggleTheme,
  });

  final SimulationController controller;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<LifePalette>()!;
    return ValueListenableBuilder<LifeStats>(
      valueListenable: controller.stats,
      builder: (context, stats, _) {
        return Row(
          children: [
            _Stat(
                label: 'GEN',
                value: stats.generation.toString().padLeft(4, '0')),
            const SizedBox(width: Space.lg),
            _Stat(
                label: 'POP',
                value: stats.population.toString().padLeft(4, '0')),
            const Spacer(),
            ValueListenableBuilder<double>(
              valueListenable: controller.speed,
              builder: (context, speed, _) {
                return Text(
                  '${speed.toStringAsFixed(0)} gen/s',
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 12,
                    fontFamily: 'monospace',
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                );
              },
            ),
            const SizedBox(width: Space.sm),
            IconButton(
              onPressed: onToggleTheme,
              tooltip: isDark ? '切换到亮色' : '切换到暗色',
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 20,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<LifePalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: palette.muted,
            fontSize: 10,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: palette.foreground,
            fontSize: 18,
            height: 1.0,
            fontWeight: FontWeight.w600,
            fontFamily: 'monospace',
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
