import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'local_image.dart';

import '../domain/catalog.dart';

abstract interface class AdminSession {
  String? read();
  void write(String? value, {bool remember = true});

  /// Whether the stored session is one that survives closing the browser.
  bool get remembered;
}

class PosHttp {
  PosHttp(this._client, this._base);
  final http.Client _client;
  final String _base;

  Future<Object?> request(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
    String? token,
  }) async {
    final request = http.Request(method, Uri.parse('$_base/$path'))
      ..headers['Accept'] = 'application/json';
    // Never forward a session token to another host through a redirect.
    request.followRedirects = false;
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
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
    return _decode(result);
  }

  Future<Object?> upload({
    required List<int> bytes,
    required String filename,
    required String mimeType,
    required String token,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_base/uploads'))
      ..headers['Accept'] = 'application/json'
      ..headers['Authorization'] = 'Bearer $token'
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
          contentType: MediaType.parse(mimeType),
        ),
      );
    request.followRedirects = false;
    final http.Response result;
    try {
      result = await (() async => http.Response.fromStream(
        await _client.send(request),
      ))().timeout(const Duration(seconds: 60));
    } on TimeoutException {
      throw const CatalogFailure('The image upload took too long. Try again.');
    } on http.ClientException {
      throw const CatalogFailure(
        'Could not reach the server. Check your connection and try again.',
      );
    }
    return _decode(result);
  }


  /// Sends several files under one field, for the menu reader: a paper menu is
  /// photographed page by page and read in one call.
  Future<Object?> multipart(
    String path, {
    required List<LocalImage> files,
    required String field,
    required String token,
    Duration timeout = const Duration(seconds: 180),
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_base/$path'))
      ..headers['Accept'] = 'application/json'
      ..headers['Authorization'] = 'Bearer $token';
    for (final file in files) {
      request.files.add(
        http.MultipartFile.fromBytes(
          field,
          file.bytes,
          filename: file.name,
          contentType: MediaType.parse(file.mimeType),
        ),
      );
    }
    request.followRedirects = false;
    final http.Response result;
    try {
      result = await (() async => http.Response.fromStream(
        await _client.send(request),
      ))().timeout(timeout);
    } on TimeoutException {
      throw const CatalogFailure(
        'Reading the menu took too long. Try again with fewer pages.',
      );
    } on http.ClientException {
      throw const CatalogFailure(
        'Could not reach the server. Check your connection and try again.',
      );
    }
    return _decode(result);
  }

  Object? _decode(http.Response result) {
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
      fieldErrors['priceEgp'] =
          'The price needs to stay below the original price saved in the catalog.';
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
