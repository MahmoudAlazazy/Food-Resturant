import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Talks to the auth endpoints of the API.
class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._client);

  final ApiClient _client;

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final Map<String, dynamic> json = await _client.post('/auth/login', <String, dynamic>{
      'email': email,
      'password': password,
    });
    return _session(json);
  }

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'name': name,
      'email': email,
      'password': password,
    };
    // A shopper may sign up without a number; the order asks for it later.
    if (phone.trim().isNotEmpty) {
      body['phone'] = phone.trim();
    }
    final Map<String, dynamic> json = await _client.post('/auth/register', body);
    return _session(json);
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

  AuthSession _session(Map<String, dynamic> json) {
    final Map<String, dynamic>? user = json['user'] as Map<String, dynamic>?;
    final Object? token = json['token'];
    if (user == null || token is! String || token.isEmpty) {
      throw const DataFailure('The server did not return an account.');
    }
    return AuthSession(
      token: token,
      user: AuthUser(
        name: user['name'] as String? ?? '',
        email: user['email'] as String? ?? '',
        phone: user['phone'] as String? ?? '',
      ),
    );
  }
}
