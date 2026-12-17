import '../domain/catalog.dart';
import '../domain/menu_import.dart';
import 'local_image.dart';
import 'pos_http.dart';

/// The two calls the menu importer needs that are not catalogue CRUD: read the
/// photographed pages into a draft, and import the reviewed draft.
class MenuImportApi {
  const MenuImportApi(this._transport);

  final PosHttp _transport;

  Future<MenuDraft> extract({
    required List<LocalImage> pages,
    required String token,
  }) async {
    final data = await _transport.multipart(
      'restaurant/menu/extract',
      files: pages,
      field: 'pages',
      token: token,
    );
    return MenuDraft.fromJson(data);
  }

  /// Stores a photo the merchant picked for a dish whose menu printed none.
  Future<String> uploadPhoto({
    required LocalImage image,
    required String token,
  }) async {
    final data = await _transport.upload(
      bytes: image.bytes,
      filename: image.name,
      mimeType: image.mimeType,
      token: token,
    );
    final url = data is Map ? data['url'] : null;
    if (url is! String || url.isEmpty) {
      throw const CatalogFailure('The photo upload did not return a link.');
    }
    return url;
  }

  Future<MenuImportResult> import({
    required List<MenuCategoryDraft> categories,
    required String token,
  }) async {
    final data = await _transport.request(
      'restaurant/menu/import',
      method: 'POST',
      token: token,
      body: {
        'categories': [
          for (final category in categories)
            {
              'name': category.name,
              'dishes': [for (final dish in category.dishes) dish.toImportJson()],
            },
        ],
      },
    );
    return MenuImportResult.fromJson(data);
  }
}
