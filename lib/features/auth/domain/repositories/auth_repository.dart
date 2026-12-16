import '../entities/auth_user.dart';

/// Source of the account session and the password recovery steps.
abstract interface class AuthRepository {
  Future<AuthUser> signIn({required String email, required String password});

  Future<AuthUser> register({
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
