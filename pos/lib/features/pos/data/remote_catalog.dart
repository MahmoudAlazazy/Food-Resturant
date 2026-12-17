import 'dart:convert';

import '../domain/catalog.dart';
import '../domain/menu_import.dart';
import '../domain/orders.dart';
import 'local_image.dart';
import 'menu_import_api.dart';
import 'pos_http.dart';

class RemoteCatalog implements CatalogRepository {
  RemoteCatalog(this._transport, this._store);
  final PosHttp _transport;
  final AdminSession _store;

  String? _token;
  RestaurantAccount? _account;

  void _restoreSession() {
    if (_token != null) return;
    final raw = _store.read();
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final token = decoded['token'];
        if (token is String) _token = token;
        _account = RestaurantAccount.fromJson(decoded['account']);
      }
    } on FormatException {
      _store.write(null);
    }
  }

  void _persist(
    String token,
    RestaurantAccount account, {
    bool? remember,
  }) {
    _token = token;
    _account = account;
    _store.write(
      jsonEncode({'token': token, 'account': account.toJson()}),
      remember: remember ?? _store.remembered,
    );
  }

  @override
  bool get isAdmin {
    _restoreSession();
    return _token != null;
  }

  @override
  RestaurantAccount? get account {
    _restoreSession();
    return _account;
  }

  /// The merchant session token, for the menu importer's own calls.
  String? get sessionToken {
    _restoreSession();
    return _token;
  }

  String _requireToken() {
    _restoreSession();
    final token = _token;
    if (token == null) {
      throw const CatalogFailure(
        'Sign in to manage the catalog.',
        unauthorized: true,
      );
    }
    return token;
  }

  RestaurantAccount _accept(Object? data, {bool remember = true}) {
    if (data is! Map) {
      throw const CatalogFailure('The server returned an unexpected response.');
    }
    final token = data['token'];
    final account = RestaurantAccount.fromJson(data['account']);
    if (token is! String || account == null) {
      throw const CatalogFailure('The server returned an unexpected response.');
    }
    _persist(token, account, remember: remember);
    return account;
  }

  @override
  Future<RestaurantAccount> signIn(
    String email,
    String password, {
    bool remember = true,
  }) async {
    final data = await _transport.request(
      'restaurant/auth/login',
      method: 'POST',
      body: {'email': email, 'password': password},
    );
    return _accept(data, remember: remember);
  }

  @override
  Future<RestaurantAccount> register(
    String restaurantName,
    String email,
    String password,
  ) async {
    final data = await _transport.request(
      'restaurant/auth/register',
      method: 'POST',
      body: {
        'restaurantName': restaurantName,
        'email': email,
        'password': password,
      },
    );
    return _accept(data);
  }

  @override
  Future<RestaurantAccount?> restore() async {
    _restoreSession();
    final token = _token;
    if (token == null) return null;
    try {
      final data = await _transport.request(
        'restaurant/auth/me',
        token: token,
      );
      final account = RestaurantAccount.fromJson(data);
      if (account != null) _persist(token, account);
      return account;
    } on CatalogFailure catch (e) {
      if (e.unauthorized) {
        signOut();
        return null;
      }
      rethrow;
    }
  }

  @override
  void signOut() {
    _token = null;
    _account = null;
    // Both stores, so nothing of this merchant is left for the next person.
    _store.write(null);
  }

  List<Map<String, dynamic>> _rows(Object? value) {
    if (value is! List) {
      throw const CatalogFailure('The catalog returned an unexpected list.');
    }
    return value.cast<Map<String, dynamic>>();
  }

  @override
  Future<Catalog> load() async {
    // A signed-out POS shows the sign-in screen, so the catalog is only ever
    // the signed-in merchant's own menu.
    final token = _requireToken();
    final values = await Future.wait([
      _transport.request('restaurant/products?includeHidden=true', token: token),
      _transport.request(
        'restaurant/categories?includeHidden=true',
        token: token,
      ),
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
            oldPrice: (r['oldPriceEgp'] as num?)?.toInt(),
            stockQuantity: (r['stockQuantity'] as num?)?.toInt() ?? 0,
            unit: r['unit'] as String? ?? 'Piece',
            isFeatured: r['isFeatured'] == true,
            inStock: r['inStock'] != false,
            calories: (r['calories'] as num?)?.toInt(),
            prepTimeMinutes: (r['prepTimeMinutes'] as num?)?.toInt(),
            tags: (r['tags'] as List?)?.whereType<String>().toList() ?? const [],
          ),
        )
        .toList();
    final categories = _rows(values[1]);
    final metadata = categories.any((row) => row['isActive'] is bool);
    return Catalog(
      products,
      categories
          .map(
            (row) => MenuCategory(
              row['id'] as String,
              row['name'] as String,
              icon: row['icon'] as String? ?? 'food',
              image: row['image'] as String? ?? '',
              description: row['description'] as String? ?? '',
              active: row['isActive'] != false,
            ),
          )
          .toList(),
      categoryMetadata: metadata,
    );
  }

  @override
  Future<void> save(ProductDraft draft, {required bool editing}) async {
    await _transport.request(
      editing
          ? 'restaurant/products/${Uri.encodeComponent(draft.id)}'
          : 'restaurant/products',
      method: editing ? 'PATCH' : 'POST',
      token: _requireToken(),
      body: {
        if (!editing) 'id': draft.id,
        'name': draft.name,
        'categoryId': draft.categoryId,
        if (draft.restaurantId.isNotEmpty) 'restaurantId': draft.restaurantId,
        'priceEgp': draft.price,
        if (draft.oldPrice != null)
          'oldPriceEgp': draft.oldPrice
        else if (editing)
          'oldPriceEgp': null,
        if (draft.description.isNotEmpty) 'description': draft.description,
        if (draft.image.isNotEmpty) 'image': draft.image,
        'isAvailable': draft.active,
        'stockQuantity': draft.stockQuantity,
        'unit': draft.unit,
        'isFeatured': draft.isFeatured,
        'inStock': draft.inStock,
        'calories': draft.calories,
        'prepTimeMinutes': draft.prepTimeMinutes,
        'tags': draft.tags,
      },
    );
  }

  @override
  Future<PosOrderPage> loadOrders({
    String? status,
    int page = 1,
    int pageSize = 8,
  }) async {
    final query = <String>[
      'page=$page',
      'pageSize=$pageSize',
      if (status != null) 'status=${Uri.encodeQueryComponent(status)}',
    ].join('&');
    final value = await _transport.request(
      'restaurant/orders?$query',
      token: _requireToken(),
    );
    if (value is! Map) return PosOrderPage.empty;
    final rows = value['items'];
    return PosOrderPage(
      items: rows is List
          ? rows.map(PosOrder.fromJson).whereType<PosOrder>().toList()
          : const [],
      page: value['page'] is num ? (value['page'] as num).toInt() : 1,
      pageSize: value['pageSize'] is num ? (value['pageSize'] as num).toInt() : 8,
      total: value['total'] is num ? (value['total'] as num).toInt() : 0,
      totalPages: value['totalPages'] is num
          ? (value['totalPages'] as num).toInt()
          : 1,
    );
  }

  @override
  Future<PosOrderCounts> loadOrderCounts() async {
    final value = await _transport.request(
      'restaurant/stats',
      token: _requireToken(),
    );
    if (value is! Map) return PosOrderCounts.empty;
    final counts = value['counts'];
    int read(String key) =>
        counts is Map && counts[key] is num ? (counts[key] as num).toInt() : 0;
    return PosOrderCounts(
      all: value['orderCount'] is num ? (value['orderCount'] as num).toInt() : 0,
      preparing: read('preparing'),
      onTheWay: read('on_the_way'),
      delivered: read('delivered'),
    );
  }

  @override
  Future<PosOrder> loadOrder(String id) async {
    final value = await _transport.request(
      'restaurant/orders/${Uri.encodeComponent(id)}',
      token: _requireToken(),
    );
    final order = PosOrder.fromJson(value);
    if (order == null) {
      throw const CatalogFailure('That order could not be read.');
    }
    return order;
  }

  @override
  Future<PosOrder> setOrderStatus(String id, String status) async {
    final value = await _transport.request(
      'restaurant/orders/${Uri.encodeComponent(id)}/status',
      method: 'PATCH',
      token: _requireToken(),
      body: {'status': status},
    );
    return PosOrder.fromJson(value) ??
        (throw const CatalogFailure('That order could not be updated.'));
  }

  @override
  Future<void> remove(String id) async {
    await _transport.request(
      'restaurant/products/${Uri.encodeComponent(id)}',
      method: 'DELETE',
      token: _requireToken(),
    );
  }

  @override
  Future<void> setActive(String id, bool active) async {
    await _transport.request(
      'restaurant/products/${Uri.encodeComponent(id)}',
      method: 'PATCH',
      token: _requireToken(),
      body: {'isAvailable': active},
    );
  }

  @override
  Future<void> saveCategory(
    CategoryDraft draft, {
    required bool editing,
    required bool metadata,
  }) async {
    await _transport.request(
      editing
          ? 'restaurant/categories/${Uri.encodeComponent(draft.id)}'
          : 'restaurant/categories',
      method: editing ? 'PATCH' : 'POST',
      token: _requireToken(),
      body: {
        if (!editing) 'id': draft.id,
        if (!editing) 'icon': draft.icon,
        'name': draft.name,
        if (metadata) 'image': draft.image.isEmpty ? null : draft.image,
        if (metadata) 'description': draft.description,
        if (metadata) 'isActive': draft.active,
      },
    );
  }

  @override
  Future<void> removeCategory(String id) async {
    await _transport.request(
      'restaurant/categories/${Uri.encodeComponent(id)}',
      method: 'DELETE',
      token: _requireToken(),
    );
  }

  @override
  Future<RestaurantProfile> loadProfile() async {
    final value = await _transport.request(
      'restaurant/profile',
      token: _requireToken(),
    );
    final profile = RestaurantProfile.fromJson(value);
    if (profile == null) {
      throw const CatalogFailure('The restaurant profile could not be read.');
    }
    return profile;
  }

  @override
  Future<RestaurantProfile> saveProfile(RestaurantProfileDraft draft) async {
    final token = _requireToken();
    final value = await _transport.request(
      'restaurant/profile',
      method: 'PATCH',
      token: token,
      body: draft.toJson(),
    );
    final profile = RestaurantProfile.fromJson(value);
    if (profile == null) {
      throw const CatalogFailure('The restaurant profile could not be read.');
    }
    // The shop name is also the name on the account, so the session carries
    // the new one straight away.
    final account = RestaurantAccount.fromJson(
      value is Map ? value['account'] : null,
    );
    if (account != null) _persist(token, account);
    return profile;
  }

  @override
  Future<String> uploadImage(
    List<int> bytes,
    String filename,
    String mimeType,
  ) async {
    final data = await _transport.upload(
      bytes: bytes,
      filename: filename,
      mimeType: mimeType,
      token: _requireToken(),
    );
    final url = data is Map ? data['url'] : null;
    if (url is! String || url.isEmpty) {
      throw const CatalogFailure('The image upload did not return a link.');
    }
    return url;
  }

  /// Reads the photographed pages into a draft. Nothing is written to the
  /// catalogue here; the merchant reviews the draft first.
  Future<MenuDraft> extractMenu(List<LocalImage> pages) =>
      MenuImportApi(_transport).extract(pages: pages, token: _requireToken());

  /// Writes the reviewed table through the same endpoint the catalogue uses, so
  /// the dishes show on every merchant screen and in the customer app.
  Future<MenuImportResult> importMenu(List<MenuCategoryDraft> categories) =>
      MenuImportApi(_transport).import(categories: categories, token: _requireToken());
}
