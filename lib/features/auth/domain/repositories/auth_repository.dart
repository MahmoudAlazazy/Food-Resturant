import '../entities/auth_session.dart';

/// Source of the account session and the password recovery steps.
abstract interface class AuthRepository {
  Future<AuthSession> signIn({required String email, required String password});

  Future<AuthSession> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> requestPasswordReset({required String email});

  Future<void> verifyCode({required String email, required String code});

  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  });
}
