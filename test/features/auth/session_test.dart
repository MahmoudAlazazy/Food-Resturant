import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madar_food/core/di/repository_providers.dart';
import 'package:madar_food/core/errors/app_failure.dart';
import 'package:madar_food/core/network/api_client.dart';
import 'package:madar_food/core/session/auth_token_holder.dart';
import 'package:madar_food/features/auth/data/datasources/session_storage.dart';
import 'package:madar_food/features/auth/domain/entities/auth_session.dart';
import 'package:madar_food/features/auth/domain/entities/auth_user.dart';
import 'package:madar_food/features/auth/domain/repositories/auth_repository.dart';
import 'package:madar_food/features/auth/presentation/state/auth_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const AuthUser _user = AuthUser(
  name: 'Amine',
  email: 'amine@madar.food',
  phone: '+213 550 12 34 56',
);

/// Answers the way the API does, without a network.
class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async => const AuthSession(token: 'token-1', user: _user);

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async => const AuthSession(token: 'token-2', user: _user);

  @override
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> verifyCode({required String email, required String code}) async {}

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {}
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a first launch starts signed out, so the app shows sign in', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(authControllerProvider).isSignedIn, isFalse);
    await _settle();
    expect(container.read(authControllerProvider).isSignedIn, isFalse);
  });

  test('the controller reports when the saved session has been read', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(authControllerProvider);
    await container.read(authControllerProvider.notifier).ready;
    expect(container.read(authControllerProvider).restoring, isFalse);
  });

  test('a saved session opens the app signed in', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'session_token': 'saved-token',
      'session_user': jsonEncode(<String, String>{
        'name': 'Amine',
        'email': 'amine@madar.food',
        'phone': '+213 550 12 34 56',
      }),
    });
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(authControllerProvider);
    await _settle();

    expect(container.read(authControllerProvider).isSignedIn, isTrue);
    expect(container.read(authTokenHolderProvider).token, 'saved-token');
  });

  test('signing in saves the session, and signing out clears it', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);
    container.read(authControllerProvider);
    await _settle();

    final bool signedIn = await container
        .read(authControllerProvider.notifier)
        .signIn(email: 'amine@madar.food', password: 'MadarFood2026!');

    expect(signedIn, isTrue);
    expect(container.read(authTokenHolderProvider).token, 'token-1');
    expect((await const SessionStorage().read())?.token, 'token-1');

    container.read(authControllerProvider.notifier).signOut();
    await _settle();

    expect(container.read(authControllerProvider).isSignedIn, isFalse);
    expect(container.read(authTokenHolderProvider).token, isNull);
    expect(await const SessionStorage().read(), isNull);
  });

  test('the client sends the token and drops the session on 401', () async {
    final AuthTokenHolder holder = AuthTokenHolder();
    final List<String?> sent = <String?>[];
    final ApiClient client = ApiClient(
      tokenHolder: holder,
      baseUrl: 'https://api.test/api',
      client: MockClient((http.Request request) async {
        sent.add(request.headers['authorization']);
        return http.Response(
          jsonEncode(<String, Object>{
            'error': <String, String>{
              'code': 'token_expired',
              'message': 'The session has expired, sign in again',
            },
          }),
          401,
        );
      }),
    );

    holder.set('token-9');
    bool expired = false;
    holder.onUnauthorized = () => expired = true;

    await expectLater(client.get('/me'), throwsA(isA<SessionExpiredFailure>()));

    expect(sent.single, 'Bearer token-9');
    expect(expired, isTrue);
  });

  test('a request without a session carries no token', () async {
    final List<String?> sent = <String?>[];
    final ApiClient client = ApiClient(
      baseUrl: 'https://api.test/api',
      client: MockClient((http.Request request) async {
        sent.add(request.headers['authorization']);
        return http.Response(
          jsonEncode(<String, Object>{'data': <String, int>{}}),
          200,
        );
      }),
    );

    await client.get('/home');
    expect(sent.single, isNull);
  });
}
