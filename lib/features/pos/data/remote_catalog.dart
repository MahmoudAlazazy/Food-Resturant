import '../domain/catalog.dart';
import 'pos_http.dart';

class RemoteCatalog implements CatalogRepository {
  RemoteCatalog(this._transport, this._session);
  final PosHttp _transport;
  final AdminSession _session;

  @override
  bool get isAdmin => _session.read() != null;

  String _requireKey() =>
      _session.read() ??
      (throw const CatalogFailure(
        'Sign in as an admin to edit the catalog.',
        unauthorized: true,
      ));

  List<Map<String, dynamic>> _rows(Object? value) {
    if (value is! List) {
      throw const CatalogFailure('The catalog returned an unexpected list.');
    }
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
          ? _transport.request('dishes')
          : _transport.request('admin/dishes?includeHidden=true', key: key),
      key == null
          ? _transport.request('categories')
          : _transport.request('admin/categories?includeHidden=true', key: key),
      key == null
          ? _transport.request('restaurants')
          : _transport.request(
              'admin/restaurants?includeHidden=true',
              key: key,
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
      _options(values[2]),
      categoryMetadata: metadata,
    );
  }

  @override
  Future<void> signIn(String password) async {
    if (password.isEmpty) {
      throw const CatalogFailure('Enter the admin password.');
    }
    try {
      await _transport.request(
        'admin/dishes?includeHidden=true',
        key: password,
      );
    } on CatalogFailure catch (e) {
      if (e.unauthorized) {
        throw const CatalogFailure('That admin password was not accepted.');
      }
      rethrow;
    }
    _session.write(password);
  }

  @override
  void signOut() => _session.write(null);

  @override
  Future<void> save(ProductDraft draft, {required bool editing}) async {
    await _transport.request(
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
        if (draft.oldPrice != null)
          'oldPriceEgp': draft.oldPrice
        else if (editing)
          'oldPriceEgp': null,
        if (draft.description.isNotEmpty) 'description': draft.description,
        if (draft.image.isNotEmpty) 'image': draft.image,
        'isAvailable': draft.active,
      },
    );
  }

  @override
  Future<void> remove(String id) async {
    await _transport.request(
      'admin/dishes/${Uri.encodeComponent(id)}',
      method: 'DELETE',
      key: _requireKey(),
    );
  }

  @override
  Future<void> setActive(String id, bool active) async {
    await _transport.request(
      'admin/dishes/${Uri.encodeComponent(id)}',
      method: 'PATCH',
      key: _requireKey(),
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
          ? 'admin/categories/${Uri.encodeComponent(draft.id)}'
          : 'admin/categories',
      method: editing ? 'PATCH' : 'POST',
      key: _requireKey(),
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
      'admin/categories/${Uri.encodeComponent(id)}',
      method: 'DELETE',
      key: _requireKey(),
    );
  }
}
