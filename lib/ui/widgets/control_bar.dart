import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.dart';
import '../../engine/simulation_controller.dart';

class ControlBar extends StatelessWidget {
  const ControlBar({super.key, required this.controller});

  final SimulationController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: controller.running,
          builder: (context, running, _) {
            return Expanded(
              child: FilledButton.icon(
                onPressed: controller.togglePlay,
                icon: Icon(
                  running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(running ? '暂停' : '运行'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(width: Space.sm),
        _SquareAction(
          icon: Icons.skip_next_rounded,
          tooltip: '单步演化',
          onPressed: controller.stepOnce,
        ),
        const SizedBox(width: Space.sm),
        ValueListenableBuilder<bool>(
          valueListenable: controller.canUndo,
          builder: (context, canUndo, _) {
            return _SquareAction(
              icon: Icons.undo_rounded,
              tooltip: '撤销',
              onPressed: canUndo ? controller.undo : null,
            );
          },
        ),
      ],
    );
  }
}

class _SquareAction extends StatelessWidget {
  const _SquareAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 56,
      child: IconButton.filledTonal(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 22),
      ),
    );
  }
}
