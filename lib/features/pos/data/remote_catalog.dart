import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/catalog.dart';

abstract interface class AdminSession {
  String? read();
  void write(String? value);
}

class RemoteCatalog implements CatalogRepository {
  RemoteCatalog(this._client, this._session, this._base);
  final http.Client _client;
  final AdminSession _session;
  final String _base;

  @override
  bool get isAdmin => _session.read() != null;

  Future<Object?> _request(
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
        'The catalog took too long to respond. Try again.',
      );
    } on http.ClientException {
      throw const CatalogFailure(
        'Could not reach the catalog. Check your connection and try again.',
      );
    }
    if (result.statusCode == 204) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(result.bodyBytes));
    } on FormatException {
      throw const CatalogFailure(
        'The catalog returned an unreadable response.',
      );
    }
    if (result.statusCode >= 200 && result.statusCode < 300 && decoded is Map) {
      return decoded['data'];
    }
    final error = decoded is Map ? decoded['error'] : null;
    final details = error is Map ? error['details'] : null;
    final fieldErrors = details is List
        ? details
              .whereType<Map<String, dynamic>>()
              .map((e) => '${e['field']} ${e['message']}')
              .join('; ')
        : '';
    final message = error is Map ? error['message'] : null;
    throw CatalogFailure(
      fieldErrors.isNotEmpty
          ? fieldErrors
          : (message is String
                ? message
                : 'The request failed (${result.statusCode}).'),
      unauthorized: result.statusCode == 401 || result.statusCode == 403,
    );
  }

  String _requireKey() =>
      _session.read() ??
      (throw const CatalogFailure(
        'Sign in as an admin to edit the catalog.',
        unauthorized: true,
      ));

  List<Map<String, dynamic>> _rows(Object? value) {
    if (value is! List)
      throw const CatalogFailure('The catalog returned an unexpected list.');
    return value.cast<Map<String, dynamic>>();
  }

  List<CatalogOption> _options(Object? value) => _rows(value)
      .map((row) => CatalogOption(row['id'] as String, row['name'] as String))
      .toList();

  @override
  Future<Catalog> load() async {
    final key = _session.read();
    final values = await Future.wait([
      key == null
          ? _request('dishes')
          : _request('admin/dishes?includeHidden=true', key: key),
      _request('categories'),
      key == null
          ? _request('restaurants')
          : _request('admin/restaurants?includeHidden=true', key: key),
    ]);
    final products = _rows(values[0])
        .map(
          (r) => Product(
            id: r['id'] as String,
            name: r['name'] as String,
            categoryId: r['categoryId'] as String,
            restaurantId: r['restaurantId'] as String,
            price: (r['priceEgp'] as num).toInt(),
            image: r['image'] as String? ?? '',
            description: r['description'] as String? ?? '',
            active: r['isAvailable'] != false,
            rating: (r['rating'] as num?)?.toDouble() ?? 0,
            ratingCount: (r['ratingCount'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList();
    return Catalog(products, _options(values[1]), _options(values[2]));
  }

  @override
  Future<void> signIn(String password) async {
    if (password.isEmpty)
      throw const CatalogFailure('Enter the admin password.');
    try {
      await _request('admin/dishes?includeHidden=true', key: password);
    } on CatalogFailure catch (e) {
      if (e.unauthorized)
        throw const CatalogFailure('That admin password was not accepted.');
      rethrow;
    }
    _session.write(password);
  }

  @override
  void signOut() => _session.write(null);

  @override
  Future<void> save(ProductDraft draft, {required bool editing}) async {
    await _request(
      editing
          ? 'admin/dishes/${Uri.encodeComponent(draft.id)}'
          : 'admin/dishes',
      method: editing ? 'PATCH' : 'POST',
      key: _requireKey(),
      body: {
        if (!editing) 'id': draft.id,
        'name': draft.name,
        'categoryId': draft.categoryId,
        'restaurantId': draft.restaurantId,
        'priceEgp': draft.price,
        if (draft.description.isNotEmpty) 'description': draft.description,
        if (draft.image.isNotEmpty) 'image': draft.image,
        'isAvailable': draft.active,
      },
    );
  }

  @override
  Future<void> remove(String id) async {
    await _request(
      'admin/dishes/${Uri.encodeComponent(id)}',
      method: 'DELETE',
      key: _requireKey(),
    );
  }

  @override
  Future<void> setActive(String id, bool active) async {
    await _request(
      'admin/dishes/${Uri.encodeComponent(id)}',
      method: 'PATCH',
      key: _requireKey(),
      body: {'isAvailable': active},
    );
  }
}
