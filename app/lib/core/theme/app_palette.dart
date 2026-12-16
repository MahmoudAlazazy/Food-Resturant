import 'package:material_ui/material_ui.dart';

/// Every colour the app paints with, as a theme extension so a screen never
/// hard-codes a value: `Theme.of(context).palette` follows the active theme.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceInput,
    required this.surfaceBar,
    required this.primary,
    required this.primaryDark,
    required this.onPrimary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.divider,
    required this.star,
    required this.overlay,
    required this.authCard,
    required this.authField,
    required this.authFieldBorder,
    required this.authOutline,
    required this.danger,
    required this.desktopBackdrop,
    required this.imageScrim,
    required this.navIcon,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color surfaceInput;
  final Color surfaceBar;
  final Color primary;
  final Color primaryDark;
  final Color onPrimary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color divider;
  final Color star;
  final Color overlay;
  final Color authCard;
  final Color authField;
  final Color authFieldBorder;
  final Color authOutline;
  final Color danger;
  final Color desktopBackdrop;
  final Color imageScrim;
  final Color navIcon;

  /// The reference design's palette, sampled from the screens.
  static const AppPalette dark = AppPalette(
    background: Color(0xFF101113),
    surface: Color(0xFF1A1B1D),
    surfaceMuted: Color(0xFF232527),
    surfaceInput: Color(0xFF262827),
    surfaceBar: Color(0xFF191A1C),
    primary: Color(0xFF12B96B),
    primaryDark: Color(0xFF0B7D44),
    onPrimary: Color(0xFF000000),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF9AA0A6),
    textTertiary: Color(0xFF6B7076),
    divider: Color(0xFF232528),
    star: Color(0xFFFFC531),
    overlay: Color(0x99101113),
    authCard: Color(0xFF0B0D0C),
    authField: Color(0xFF1F2120),
    authFieldBorder: Color(0xFF2C2F2D),
    authOutline: Color(0xFF3C403E),
    danger: Color(0xFFFF5C5C),
    desktopBackdrop: Color(0xFF050606),
    imageScrim: Color(0xCC101113),
    navIcon: Color(0xFF9AA0A6),
  );

  /// The light theme: same brand green, paper-white surfaces, dark ink.
  static const AppPalette light = AppPalette(
    background: Color(0xFFF6F7F5),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEFF1EE),
    surfaceInput: Color(0xFFF1F3F0),
    surfaceBar: Color(0xFFFFFFFF),
    primary: Color(0xFF12B96B),
    primaryDark: Color(0xFF0B7D44),
    onPrimary: Color(0xFF052E19),
    textPrimary: Color(0xFF101311),
    textSecondary: Color(0xFF5B6360),
    textTertiary: Color(0xFF8A918E),
    divider: Color(0xFFE3E6E2),
    star: Color(0xFFF2A600),
    overlay: Color(0x66FFFFFF),
    authCard: Color(0xFFFFFFFF),
    authField: Color(0xFFF3F5F2),
    authFieldBorder: Color(0xFFDDE1DC),
    authOutline: Color(0xFFC9CEC8),
    danger: Color(0xFFD93A3A),
    desktopBackdrop: Color(0xFFEFF1EE),
    imageScrim: Color(0xCC0B0F0D),
    navIcon: Color(0xFF5B6360),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceInput,
    Color? surfaceBar,
    Color? primary,
    Color? primaryDark,
    Color? onPrimary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? divider,
    Color? star,
    Color? overlay,
    Color? authCard,
    Color? authField,
    Color? authFieldBorder,
    Color? authOutline,
    Color? danger,
    Color? desktopBackdrop,
    Color? imageScrim,
    Color? navIcon,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceInput: surfaceInput ?? this.surfaceInput,
      surfaceBar: surfaceBar ?? this.surfaceBar,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      onPrimary: onPrimary ?? this.onPrimary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      divider: divider ?? this.divider,
      star: star ?? this.star,
      overlay: overlay ?? this.overlay,
      authCard: authCard ?? this.authCard,
      authField: authField ?? this.authField,
      authFieldBorder: authFieldBorder ?? this.authFieldBorder,
      authOutline: authOutline ?? this.authOutline,
      danger: danger ?? this.danger,
      desktopBackdrop: desktopBackdrop ?? this.desktopBackdrop,
      imageScrim: imageScrim ?? this.imageScrim,
      navIcon: navIcon ?? this.navIcon,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      surfaceInput: Color.lerp(surfaceInput, other.surfaceInput, t)!,
      surfaceBar: Color.lerp(surfaceBar, other.surfaceBar, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      star: Color.lerp(star, other.star, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
      authCard: Color.lerp(authCard, other.authCard, t)!,
      authField: Color.lerp(authField, other.authField, t)!,
      authFieldBorder: Color.lerp(authFieldBorder, other.authFieldBorder, t)!,
      authOutline: Color.lerp(authOutline, other.authOutline, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      desktopBackdrop: Color.lerp(desktopBackdrop, other.desktopBackdrop, t)!,
      imageScrim: Color.lerp(imageScrim, other.imageScrim, t)!,
      navIcon: Color.lerp(navIcon, other.navIcon, t)!,
    );
  }
}

/// `context.palette` instead of `AppColors.something`.
extension PaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
