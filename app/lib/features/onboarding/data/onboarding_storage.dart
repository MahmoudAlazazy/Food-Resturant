import 'package:shared_preferences/shared_preferences.dart';

/// Remembers that the intro carousel has been seen, so it only shows once.
abstract final class OnboardingStorage {
  static const String _key = 'onboarding_seen';

  static Future<bool> seen() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> markSeen() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}
