import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../engine/simulation_controller.dart';

class ToolBar extends StatelessWidget {
  const ToolBar({
    super.key,
    required this.controller,
    required this.onRandom,
    required this.onClear,
    required this.onPresets,
    required this.onSettings,
  });

  final SimulationController controller;
  final VoidCallback onRandom;
  final VoidCallback onClear;
  final VoidCallback onPresets;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<LifePalette>()!;
    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ValueListenableBuilder<ToolMode>(
          valueListenable: controller.tool,
          builder: (context, tool, _) {
            return SegmentedButton<ToolMode>(
              segments: const [
                ButtonSegment<ToolMode>(
                  value: ToolMode.draw,
                  icon: Icon(Icons.brush_outlined, size: 18),
                  label: Text('画笔'),
                ),
                ButtonSegment<ToolMode>(
                  value: ToolMode.erase,
                  icon: Icon(Icons.cleaning_services_outlined, size: 18),
                  label: Text('橡皮'),
                ),
              ],
              selected: {tool},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                controller.tool.value = selection.first;
              },
            );
          },
        ),
        _ToolButton(
          icon: Icons.casino_outlined,
          tooltip: '随机填充',
          onPressed: onRandom,
        ),
        _ToolButton(
          icon: Icons.grid_view_rounded,
          tooltip: '预设图案',
          onPressed: onPresets,
        ),
        ValueListenableBuilder<bool>(
          valueListenable: controller.wrap,
          builder: (context, wrap, _) {
            return _ToolButton(
              icon: Icons.all_inclusive,
              tooltip: wrap ? '边界环绕：开' : '边界环绕：关',
              onPressed: () => controller.setWrap(!wrap),
              selected: wrap,
              selectedColor: palette.accent,
            );
          },
        ),
        _ToolButton(
          icon: Icons.delete_outline_rounded,
          tooltip: '清空',
          onPressed: onClear,
          color: palette.danger,
        ),
        _ToolButton(
          icon: Icons.tune_rounded,
          tooltip: '设置',
          onPressed: onSettings,
        ),
      ],
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    this.selectedColor,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;
  final Color? selectedColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<LifePalette>()!;
    return SizedBox.square(
      dimension: 48,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 21),
        color: color ?? palette.foreground,
        style: IconButton.styleFrom(
          backgroundColor: selected
              ? (selectedColor ?? palette.accent).withValues(alpha: 0.16)
              : palette.surface,
          foregroundColor: selected ? (selectedColor ?? palette.accent) : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.sm),
            side: BorderSide(color: palette.gridLine),
          ),
        ),
      ),
    );
  }
}
