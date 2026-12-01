import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../domain/patterns.dart';
import '../../engine/simulation_controller.dart';

Future<void> showPresetSheet(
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
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 560),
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
                  '预设图案',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: Space.sm),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: lifePatterns.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: Space.sm),
                    itemBuilder: (context, index) {
                      final pattern = lifePatterns[index];
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Radii.md),
                        ),
                        tileColor: palette.canvas,
                        leading: Icon(
                          Icons.grid_on_rounded,
                          color: palette.accent,
                        ),
                        title: Text(pattern.name),
                        subtitle: Text(
                          '${pattern.width} × ${pattern.height} · '
                          '${pattern.population} cells',
                          style: TextStyle(color: palette.muted),
                        ),
                        onTap: () {
                          controller.loadPattern(pattern);
                          Navigator.of(sheetContext).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
