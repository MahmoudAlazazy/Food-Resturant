class Product {
  const Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.restaurantId,
    required this.price,
    required this.image,
    required this.description,
    required this.active,
    required this.rating,
    required this.ratingCount,
    this.oldPrice,
  });
  final String id, name, categoryId, restaurantId, image, description;
  final int price, ratingCount;

  /// The struck-through list price, when the product is discounted.
  final int? oldPrice;
  final double rating;
  final bool active;
}

class CatalogOption {
  const CatalogOption(this.id, this.name);
  final String id, name;
}

class MenuCategory extends CatalogOption {
  const MenuCategory(
    super.id,
    super.name, {
    required this.icon,
    this.image = '',
    this.description = '',
    this.active = true,
  });
  final String icon, image, description;
  final bool active;
}

class CategoryDraft {
  const CategoryDraft(
    this.id,
    this.name,
    this.icon,
    this.image,
    this.description,
    this.active,
  );
  final String id, name, icon, image, description;
  final bool active;
}

class ProductDraft {
  const ProductDraft({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.restaurantId,
    required this.price,
    required this.description,
    required this.image,
    required this.active,
    this.oldPrice,
  });
  final String id, name, categoryId, restaurantId, description, image;
  final int price;
  final bool active;
  final int? oldPrice;
}

class Catalog {
  const Catalog(
    this.products,
    this.categories,
    this.restaurants, {
    this.categoryMetadata = false,
  });
  final List<Product> products;
  final List<MenuCategory> categories;
  final List<CatalogOption> restaurants;
  final bool categoryMetadata;
}

class CatalogFailure implements Exception {
  const CatalogFailure(
    this.message, {
    this.unauthorized = false,
    this.fields = const {},
  });
  final String message;
  final bool unauthorized;
  final Map<String, String> fields;
}

abstract interface class CatalogRepository {
  bool get isAdmin;
  Future<Catalog> load();
  Future<void> signIn(String password);
  void signOut();
  Future<void> save(ProductDraft draft, {required bool editing});
  Future<void> remove(String id);
  Future<void> setActive(String id, bool active);
  Future<void> saveCategory(
    CategoryDraft draft, {
    required bool editing,
    required bool metadata,
  });
  Future<void> removeCategory(String id);
}
