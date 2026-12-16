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
  });
  final String id, name, categoryId, restaurantId, image, description;
  final int price, ratingCount;
  final double rating;
  final bool active;
}

class CatalogOption {
  const CatalogOption(this.id, this.name);
  final String id, name;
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
  });
  final String id, name, categoryId, restaurantId, description, image;
  final int price;
  final bool active;
}

class Catalog {
  const Catalog(this.products, this.categories, this.restaurants);
  final List<Product> products;
  final List<CatalogOption> categories, restaurants;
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
}
