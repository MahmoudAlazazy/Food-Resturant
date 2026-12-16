import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../errors/app_failure.dart';

/// Thin JSON client for the Madar Food API. Every call answers with the
/// `{ "data": ... }` envelope the API uses, and every failure becomes a
/// [DataFailure] with a message the screens can show.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> patch(String path, Map<String, dynamic> body) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final Uri uri = Uri.parse('$_baseUrl$path');
    try {
      final http.Request request = http.Request(method, uri)
        ..headers['accept'] = 'application/json';
      if (body != null) {
        request.headers['content-type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final http.StreamedResponse streamed = await _client
          .send(request)
          .timeout(AppConfig.requestTimeout);
      final String payload = await streamed.stream.bytesToString();
      final Object? decoded = _decode(payload);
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
        return <String, dynamic>{'items': decoded['data']};
      }
      return <String, dynamic>{};
    } on TimeoutException {
      throw const DataFailure(
        'The server is taking too long to answer. Check your connection and '
        'try again.',
      );
    } on DataFailure {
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
