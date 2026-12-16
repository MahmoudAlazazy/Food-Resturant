import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_typography.dart';

/// The two themes of the app. Both carry the same palette extension, so a
/// screen reads its colours from `context.palette` and follows the theme.
abstract final class AppTheme {
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      secondary: palette.primary,
      onSecondary: palette.onPrimary,
      surface: palette.background,
      onSurface: palette.textPrimary,
      error: palette.danger,
      onError: palette.textPrimary,
      outline: palette.divider,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      fontFamily: AppTypography.fontFamily,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      dividerColor: palette.divider,
      iconTheme: IconThemeData(color: palette.textPrimary),
      textTheme: TextTheme(
        displayLarge: _ink(AppTypography.display, palette),
        headlineSmall: _ink(AppTypography.screenTitle, palette),
        titleMedium: _ink(AppTypography.cardTitle, palette),
        bodyMedium: _ink(AppTypography.body, palette),
        labelSmall: _ink(AppTypography.caption, palette),
      ),
    );
  }

  /// The type scale keeps its own colours for the dark design; the light theme
  /// swaps only the text colours so weights and sizes stay identical.
  static TextStyle _ink(TextStyle style, AppPalette palette) {
    final Color colour = style.color ?? palette.textPrimary;
    final Color mapped = switch (colour) {
      const Color(0xFFFFFFFF) => palette.textPrimary,
      const Color(0xFF9AA0A6) => palette.textSecondary,
      const Color(0xFF6B7076) => palette.textTertiary,
      _ => colour,
    };
    return style.copyWith(color: mapped);
  }
}
