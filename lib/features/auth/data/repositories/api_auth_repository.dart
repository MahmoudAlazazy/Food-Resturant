import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Talks to the auth endpoints of the API.
class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._client);

  final ApiClient _client;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final Map<String, dynamic> json = await _client.post('/auth/login', <String, dynamic>{
      'email': email,
      'password': password,
    });
    return _user(json);
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final Map<String, dynamic> json = await _client.post('/auth/register', <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
    });
    return _user(json);
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await _client.post('/auth/forgot-password', <String, dynamic>{'email': email});
  }

  @override
  Future<void> verifyCode({required String email, required String code}) async {
    await _client.post('/auth/verify-code', <String, dynamic>{
      'email': email,
      'code': code,
    });
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    await _client.post('/auth/reset-password', <String, dynamic>{
      'email': email,
      'code': code,
      'password': password,
    });
  }

  AuthUser _user(Map<String, dynamic> json) {
    final Map<String, dynamic>? user = json['user'] as Map<String, dynamic>?;
    if (user == null) {
      throw const DataFailure('The server did not return an account.');
    }
    return AuthUser(
      name: user['name'] as String? ?? '',
      email: user['email'] as String? ?? '',
      phone: user['phone'] as String? ?? '',
    );
  }
}
