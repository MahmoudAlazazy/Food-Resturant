import 'auth_user.dart';

/// The signed in account together with the token every later request carries.
class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AuthUser user;
}
