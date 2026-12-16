import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';

/// Remembers the signed in account on the device so a reload goes straight to
/// the app instead of asking for the password again.
class SessionStorage {
  const SessionStorage();

  static const String _tokenKey = 'session_token';
  static const String _userKey = 'session_user';

  Future<AuthSession?> read() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString(_tokenKey);
    final String? raw = prefs.getString(_userKey);
    if (token == null || token.isEmpty || raw == null) {
      return null;
    }
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return null;
    }
    return AuthSession(
      token: token,
      user: AuthUser(
        name: decoded['name'] as String? ?? '',
        email: decoded['email'] as String? ?? '',
        phone: decoded['phone'] as String? ?? '',
      ),
    );
  }

  Future<void> write(AuthSession session) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, session.token);
    await prefs.setString(
      _userKey,
      jsonEncode(<String, String>{
        'name': session.user.name,
        'email': session.user.email,
        'phone': session.user.phone,
      }),
    );
  }

  Future<void> clear() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
