import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/catalog.dart';

abstract interface class AdminSession {
  String? read();
  void write(String? value);
}

class PosHttp {
  PosHttp(this._client, this._base);
  final http.Client _client;
  final String _base;

  Future<Object?> request(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
    String? key,
  }) async {
    final request = http.Request(method, Uri.parse('$_base/$path'))
      ..headers['Accept'] = 'application/json';
    // Never forward an admin key to another host through a redirect.
    request.followRedirects = false;
    if (key != null) request.headers['X-Admin-Key'] = key;
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final http.Response result;
    try {
      result = await (() async => http.Response.fromStream(
        await _client.send(request),
      ))().timeout(const Duration(seconds: 45));
    } on TimeoutException {
      throw const CatalogFailure(
        'The server took too long to respond. Try again.',
      );
    } on http.ClientException {
      throw const CatalogFailure(
        'Could not reach the server. Check your connection and try again.',
      );
    }
    if (result.statusCode == 204) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(result.bodyBytes));
    } on FormatException {
      throw const CatalogFailure('The server returned an unreadable response.');
    }
    if (result.statusCode >= 200 && result.statusCode < 300 && decoded is Map) {
      return decoded['data'];
    }
    final error = decoded is Map ? decoded['error'] : null;
    final details = error is Map ? error['details'] : null;
    final fieldErrors = <String, String>{};
    if (details is List) {
      for (final detail in details.whereType<Map<String, dynamic>>()) {
        final field = detail['field'];
        final message = detail['message'];
        if (field is String && message is String) fieldErrors[field] = message;
      }
    }
    if (error is Map && error['code'] == 'dish_exists') {
      fieldErrors['id'] = 'This product ID already exists';
    }
    if (error is Map && error['code'] == 'invalid_price_pair') {
      fieldErrors['priceEgp'] = 'The price needs to stay below the original price saved in the catalog.';
    }
    final message = error is Map ? error['message'] : null;
    throw CatalogFailure(
      message is String
          ? message
          : 'The request failed (${result.statusCode}).',
      fields: fieldErrors,
      unauthorized: result.statusCode == 401 || result.statusCode == 403,
    );
  }
}
