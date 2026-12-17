import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../errors/app_failure.dart';
import '../session/auth_token_holder.dart';

/// Thin JSON client for the Madar Food API. Every call answers with the
/// `{ "data": ... }` envelope the API uses, and every failure becomes a
/// [DataFailure] with a message the screens can show.
class ApiClient {
  ApiClient({
    http.Client? client,
    String? baseUrl,
    AuthTokenHolder? tokenHolder,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
       _session = tokenHolder;

  final http.Client _client;
  final String _baseUrl;
  final AuthTokenHolder? _session;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> patch(String path, Map<String, dynamic> body) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final Uri uri = Uri.parse('$_baseUrl$path');
    try {
      final http.Request request = http.Request(method, uri)
        ..headers['accept'] = 'application/json';
      // A reload fires page requests before the saved session is read; sending
      // them bare would come back 401 and look like an ended session.
      if (_session != null && !_session.isReady) {
        await _session.ready.timeout(
          const Duration(seconds: 10),
          onTimeout: () {},
        );
      }
      // The sign in and sign up calls never carry a session: a 401 from them
      // means the credentials were refused, not that a session ended. The
      // profile call sits under /auth and does carry one.
      final bool carriesSession =
          !path.startsWith('/auth/') || path == '/auth/me';
      final String? token = carriesSession ? _session?.token : null;
      if (token != null && token.isNotEmpty) {
        request.headers['authorization'] = 'Bearer $token';
      }
      if (body != null) {
        request.headers['content-type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final http.StreamedResponse streamed = await _client
          .send(request)
          .timeout(AppConfig.requestTimeout);
      final String payload = await streamed.stream.bytesToString();
      final Object? decoded = _decode(payload);
      if (streamed.statusCode == 401) {
        // Only a request that actually carried a token can tell us the session
        // is over; a call made before the session was read, or a sign in with
        // the wrong password, must not read as an ended session.
        if (token != null && token.isNotEmpty) {
          _session?.onUnauthorized?.call();
          throw const SessionExpiredFailure(
            'Your session has ended. Sign in again to continue.',
          );
        }
        throw DataFailure(_errorMessage(decoded));
      }
      if (streamed.statusCode >= 400) {
        throw DataFailure(_errorMessage(decoded));
      }
      if (decoded == null && payload.isNotEmpty) {
        throw const DataFailure(
          'The server sent an answer the app could not read. Try again.',
        );
      }
      if (decoded is Map<String, dynamic> && decoded['data'] is Map) {
        return Map<String, dynamic>.from(decoded['data'] as Map);
      }
      if (decoded is Map<String, dynamic> && decoded['data'] is List) {
        return <String, dynamic>{
          'items': decoded['data'],
          if (decoded['meta'] is Map)
            'meta': Map<String, dynamic>.from(decoded['meta'] as Map),
        };
      }
      return <String, dynamic>{};
    } on TimeoutException {
      throw const DataFailure(
        'The server is taking too long to answer. Check your connection and '
        'try again.',
      );
    } on AppFailure {
      rethrow;
    } catch (_) {
      throw const DataFailure(
        'We could not reach the server. Check your connection and try again.',
      );
    }
  }

  Object? _decode(String payload) {
    if (payload.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(payload);
    } on FormatException {
      return null;
    }
  }

  String _errorMessage(Object? decoded) {
    if (decoded is Map && decoded['error'] is Map) {
      final Object? message = (decoded['error'] as Map)['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
    }
    return 'The server refused the request. Try again.';
  }
}
