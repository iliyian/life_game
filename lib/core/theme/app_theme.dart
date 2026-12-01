import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

@immutable
class LifePalette extends ThemeExtension<LifePalette> {
  const LifePalette({
    required this.canvas,
    required this.cell,
    required this.gridLine,
    required this.surface,
    required this.foreground,
    required this.muted,
    required this.accent,
    required this.danger,
  });

  final Color canvas;
  final Color cell;
  final Color gridLine;
  final Color surface;
  final Color foreground;
  final Color muted;
  final Color accent;
  final Color danger;

  static const LifePalette dark = LifePalette(
    canvas: Color(0xFF0A0A0B),
    cell: Color(0xFFE6F4EA),
    gridLine: Color(0xFF2A2A30),
    surface: Color(0xFF121214),
    foreground: Color(0xFFF4F4F5),
    muted: Color(0xFFA1A1AA),
    accent: Color(0xFF22C55E),
    danger: Color(0xFFF87171),
  );

  static const LifePalette light = LifePalette(
    canvas: Color(0xFFFAFAFA),
    cell: Color(0xFF18181B),
    gridLine: Color(0xFFD4D4D8),
    surface: Color(0xFFFFFFFF),
    foreground: Color(0xFF09090B),
    muted: Color(0xFF475569),
    accent: Color(0xFF15803D),
    danger: Color(0xFFDC2626),
  );

  @override
  LifePalette copyWith({
    Color? canvas,
    Color? cell,
    Color? gridLine,
    Color? surface,
    Color? foreground,
    Color? muted,
    Color? accent,
    Color? danger,
  }) {
    return LifePalette(
      canvas: canvas ?? this.canvas,
      cell: cell ?? this.cell,
      gridLine: gridLine ?? this.gridLine,
      surface: surface ?? this.surface,
      foreground: foreground ?? this.foreground,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      danger: danger ?? this.danger,
    );
  }

  @override
  LifePalette lerp(covariant LifePalette? other, double t) {
    if (other == null) return this;
    return LifePalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      cell: Color.lerp(cell, other.cell, t)!,
      gridLine: Color.lerp(gridLine, other.gridLine, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData get dark => _build(Brightness.dark, LifePalette.dark);

  static ThemeData get light => _build(Brightness.light, LifePalette.light);

  static ThemeData _build(Brightness brightness, LifePalette palette) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
    ).copyWith(
      primary: palette.accent,
      onPrimary: isDark ? const Color(0xFF04140A) : Colors.white,
      surface: palette.surface,
      onSurface: palette.foreground,
      error: palette.danger,
      onError: isDark ? const Color(0xFF2A0808) : Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.canvas,
      fontFamily: 'Mi Sans',
      extensions: <ThemeExtension<dynamic>>[palette],
      visualDensity: VisualDensity.standard,
    );

    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.md),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: palette.foreground,
        displayColor: palette.foreground,
      ),
      iconTheme: IconThemeData(color: palette.foreground),
      dividerTheme: DividerThemeData(color: palette.gridLine, thickness: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: rounded,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: rounded,
          side: BorderSide(color: palette.gridLine),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll<OutlinedBorder>(rounded),
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.surface,
        contentTextStyle: TextStyle(color: palette.foreground),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(color: palette.gridLine),
        ),
        textStyle: TextStyle(color: palette.foreground, fontSize: 12),
      ),
    );
  }
}
