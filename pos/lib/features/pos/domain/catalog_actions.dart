import '../data/local_image.dart';
import 'catalog.dart';
import 'menu_import.dart';
import 'orders.dart';

enum ProductStatus { all, active, inactive }

class CatalogActions {
  const CatalogActions(this.repo);
  final CatalogRepository repo;

  Future<Catalog> load() => repo.load();
  Future<PosOrderCounts> loadOrderCounts() => repo.loadOrderCounts();
  RestaurantAccount? get account => repo.account;
  Future<RestaurantAccount> signIn(
    String email,
    String password, {
    bool remember = true,
  }) => repo.signIn(email.trim(), password, remember: remember);
  Future<RestaurantAccount> register(
    String restaurantName,
    String email,
    String password,
  ) => repo.register(restaurantName.trim(), email.trim(), password);
  Future<RestaurantAccount?> restore() => repo.restore();
  void signOut() => repo.signOut();
  Future<String> uploadImage(List<int> bytes, String filename, String type) =>
      repo.uploadImage(bytes, filename, type);

  Future<MenuDraft> extractMenu(List<LocalImage> pages) =>
      repo.extractMenu(pages);

  Future<MenuImportResult> importMenu(List<MenuCategoryDraft> categories) =>
      repo.importMenu(categories);
  Future<void> remove(Product product) => repo.remove(product.id);
  Future<void> toggle(Product product) =>
      repo.setActive(product.id, !product.active);
  Future<void> save(ProductDraft draft, {required bool editing}) =>
      repo.save(draft, editing: editing);

  Future<void> saveCategory(
    CategoryDraft draft, {
    required bool editing,
    required bool metadata,
  }) => repo.saveCategory(draft, editing: editing, metadata: metadata);
  Future<void> removeCategory(MenuCategory category) =>
      repo.removeCategory(category.id);

  static List<Product> filter(
    List<Product> products,
    String search,
    String? category,
    ProductStatus status,
  ) {
    final query = search.trim().toLowerCase();
    return products
        .where(
          (p) =>
              (category == null || p.categoryId == category) &&
              (status == ProductStatus.all ||
                  p.active == (status == ProductStatus.active)) &&
              (p.name.toLowerCase().contains(query) || p.id.contains(query)),
        )
        .toList();
  }

  static String slug(String name) => name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  static String csv(Iterable<Product> products) {
    // Quote cells, and neutralize formula-like text for spreadsheet imports.
    String cell(String value) {
      final safe = RegExp(r'^\s*[=+@\-\t\r\n]').hasMatch(value)
          ? "'$value"
          : value;
      return '"${safe.replaceAll('"', '""')}"';
    }

    return [
      'Name,ID,Category,Restaurant,Price (EGP),Status,Rating,Reviews',
      for (final p in products)
        [
          p.name,
          p.id,
          p.categoryId,
          p.restaurantId,
          '${p.price}',
          p.active ? 'Active' : 'Inactive',
          '${p.rating}',
          '${p.ratingCount}',
        ].map(cell).join(','),
    ].join('\r\n');
  }
}
