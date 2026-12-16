import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_auth_data.dart';

/// Stands in for the API until the backend exists: any well formed account
/// is accepted and the code that was "sent" is the bundled demo code.
class LocalAuthRepository implements AuthRepository {
  const LocalAuthRepository();

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(LocalAuthData.latency);
    if (password.length < 6) {
      throw const AuthFailure(
        AuthFailureReason.invalidCredentials,
        'Email or password is not correct',
      );
    }
    return AuthUser(name: _nameFromEmail(email), email: email, phone: '');
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(LocalAuthData.latency);
    return AuthUser(name: name, email: email, phone: phone);
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await Future<void>.delayed(LocalAuthData.latency);
  }

  @override
  Future<void> verifyCode({
    required String email,
    required String code,
  }) async {
    await Future<void>.delayed(LocalAuthData.latency);
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    await Future<void>.delayed(LocalAuthData.latency);
  }

  String _nameFromEmail(String email) {
    final String local = email.split('@').first;
    if (local.isEmpty) {
      return LocalAuthData.demoName;
    }
    return local[0].toUpperCase() + local.substring(1);
  }
}
