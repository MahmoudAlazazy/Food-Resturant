import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the chosen theme is remembered between launches.
abstract interface class ThemePreference {
  Future<ThemeMode> read();

  Future<void> write(ThemeMode mode);
}

/// Stores the choice on the device, so a reload comes back to it.
class LocalThemePreference implements ThemePreference {
  const LocalThemePreference();

  static const String _key = 'theme_mode';

  @override
  Future<ThemeMode> read() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return switch (prefs.getString(_key)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.dark,
    };
  }

  @override
  Future<void> write(ThemeMode mode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode == ThemeMode.light ? 'light' : 'dark');
  }
}

final themePreferenceProvider = Provider<ThemePreference>(
  (ref) => const LocalThemePreference(),
);

/// The active theme. Dark until the saved choice arrives, which is what a
/// first launch gets.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _restore();
    return ThemeMode.dark;
  }

  Future<void> _restore() async {
    final ThemeMode saved = await ref.read(themePreferenceProvider).read();
    if (saved != state) {
      state = saved;
    }
  }

  /// Flips between the two themes and remembers the choice.
  Future<void> toggle() async {
    final ThemeMode next =
        state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    state = next;
    await ref.read(themePreferenceProvider).write(next);
  }
}
