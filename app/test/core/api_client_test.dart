import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madar_food/core/errors/app_failure.dart';
import 'package:madar_food/core/network/api_client.dart';
import 'package:madar_food/core/session/auth_token_holder.dart';

ApiClient clientFor(MockClient mock) =>
    ApiClient(client: mock, baseUrl: 'https://api.test/api');

void main() {
  test('reads a single object out of the data envelope', () async {
    final ApiClient client = clientFor(
      MockClient(
        (http.Request request) async => http.Response(
          jsonEncode(<String, Object>{
            'data': <String, Object>{'id': 'pizza-31', 'name': 'Pizza 31'},
          }),
          200,
        ),
      ),
    );

    expect(await client.get('/restaurants/pizza-31'), <String, Object>{
      'id': 'pizza-31',
      'name': 'Pizza 31',
    });
  });

  test('wraps a list envelope under items', () async {
    final ApiClient client = clientFor(
      MockClient(
        (http.Request request) async => http.Response(
          jsonEncode(<String, Object>{
            'data': <Object>[
              <String, Object>{'id': 'a'},
              <String, Object>{'id': 'b'},
            ],
          }),
          200,
        ),
      ),
    );

    final Map<String, dynamic> result = await client.get('/restaurants');
    expect(result['items'], hasLength(2));
  });

  test('sends the body and the json content type on post', () async {
    late http.Request seen;
    final ApiClient client = clientFor(
      MockClient((http.Request request) async {
        seen = request;
        return http.Response(jsonEncode(<String, Object>{'data': <String, Object>{}}), 201);
      }),
    );

    await client.post('/auth/login', <String, dynamic>{'email': 'a@b.co'});

    expect(seen.method, 'POST');
    expect(seen.headers['content-type'], contains('application/json'));
    expect(jsonDecode(seen.body), <String, Object>{'email': 'a@b.co'});
  });

  test('turns the api error envelope into its message', () async {
    final ApiClient client = clientFor(
      MockClient(
        (http.Request request) async => http.Response(
          jsonEncode(<String, Object>{
            'error': <String, Object>{
              'code': 'validation_failed',
              'message': 'The request has invalid fields',
            },
          }),
          400,
        ),
      ),
    );

    await expectLater(
      client.post('/auth/register', <String, dynamic>{}),
      throwsA(
        isA<DataFailure>().having(
          (DataFailure failure) => failure.message,
          'message',
          'The request has invalid fields',
        ),
      ),
    );
  });

  test('falls back to a readable message when the error has no envelope', () async {
    final ApiClient client = clientFor(
      MockClient((http.Request request) async => http.Response('oops', 500)),
    );

    await expectLater(
      client.get('/home'),
      throwsA(
        isA<DataFailure>().having(
          (DataFailure failure) => failure.message,
          'message',
          'The server refused the request. Try again.',
        ),
      ),
    );
  });

  test('reports a slow server as a timeout', () async {
    final ApiClient client = clientFor(
      MockClient((http.Request request) => Future<http.Response>.error(
        TimeoutException('slow'),
      )),
    );

    await expectLater(
      client.get('/home'),
      throwsA(
        isA<DataFailure>().having(
          (DataFailure failure) => failure.message,
          'message',
          contains('taking too long'),
        ),
      ),
    );
  });

  test('reports an unreachable server instead of throwing a client error', () async {
    final ApiClient client = clientFor(
      MockClient((http.Request request) => Future<http.Response>.error(
        http.ClientException('connection refused'),
      )),
    );

    await expectLater(
      client.get('/home'),
      throwsA(
        isA<DataFailure>().having(
          (DataFailure failure) => failure.message,
          'message',
          contains('could not reach the server'),
        ),
      ),
    );
  });

  test('waits for the saved session before sending a request', () async {
    final AuthTokenHolder holder = AuthTokenHolder();
    String? sentAuthorization;
    final ApiClient client = ApiClient(
      baseUrl: 'https://api.test/api',
      tokenHolder: holder,
      client: MockClient((http.Request request) async {
        sentAuthorization = request.headers['authorization'];
        return http.Response(
          jsonEncode(<String, Object>{
            'data': <String, Object>{'id': 'order-1832'},
          }),
          200,
        );
      }),
    );

    final Future<Map<String, dynamic>> call = client.get('/me/orders');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(sentAuthorization, isNull, reason: 'nothing sent before the session');

    holder.set('token-1');
    expect((await call)['id'], 'order-1832');
    expect(sentAuthorization, 'Bearer token-1');
  });

  test('a refused sign in is a plain failure, not an ended session', () async {
    final AuthTokenHolder holder = AuthTokenHolder()..markReady();
    final ApiClient client = ApiClient(
      baseUrl: 'https://api.test/api',
      tokenHolder: holder,
      client: MockClient(
        (http.Request request) async => http.Response(
          jsonEncode(<String, Object>{
            'error': <String, Object>{
              'code': 'invalid_credentials',
              'message': 'Email or password is not correct',
              'details': <Object>[],
            },
          }),
          401,
        ),
      ),
    );

    await expectLater(
      client.post('/auth/login', <String, dynamic>{'email': 'a', 'password': 'b'}),
      throwsA(
        isA<DataFailure>().having(
          (DataFailure failure) => failure.message,
          'message',
          'Email or password is not correct',
        ),
      ),
    );
  });

  test('a 401 on a request without a session is not an ended session', () async {
    final AuthTokenHolder holder = AuthTokenHolder()..markReady();
    final ApiClient client = ApiClient(
      baseUrl: 'https://api.test/api',
      tokenHolder: holder,
      client: MockClient(
        (http.Request request) async => http.Response(
          jsonEncode(<String, Object>{
            'error': <String, Object>{
              'code': 'unauthorized',
              'message': 'Sign in to continue',
              'details': <Object>[],
            },
          }),
          401,
        ),
      ),
    );

    await expectLater(
      client.get('/me/orders'),
      throwsA(isA<DataFailure>()),
    );
  });
}
