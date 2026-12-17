import 'orders.dart';

class RestaurantAccount {
  const RestaurantAccount({
    required this.id,
    required this.email,
    required this.restaurantName,
    this.restaurantId = '',
  });
  final String id, email, restaurantName, restaurantId;

  Map<String, Object?> toJson() => {
    'id': id,
    'email': email,
    'restaurantName': restaurantName,
    'restaurantId': restaurantId,
  };

  static RestaurantAccount? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final email = value['email'];
    final name = value['restaurantName'];
    if (id is! String || email is! String || name is! String) return null;
    return RestaurantAccount(
      id: id,
      email: email,
      restaurantName: name,
      restaurantId: value['restaurantId'] is String
          ? value['restaurantId'] as String
          : '',
    );
  }
}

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
    this.stockQuantity = 0,
    this.unit = 'Piece',
    this.isFeatured = false,
    this.inStock = true,
    this.calories,
    this.prepTimeMinutes,
    this.tags = const [],
  });
  final String id, name, categoryId, restaurantId, image, description;
  final int price, ratingCount;
  final double rating;
  final bool active;

  /// The struck-through list price, when the product is discounted.
  final int? oldPrice;
  final int stockQuantity;
  final String unit;
  final bool isFeatured, inStock;
  final int? calories, prepTimeMinutes;
  final List<String> tags;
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
    this.stockQuantity = 0,
    this.unit = 'Piece',
    this.isFeatured = false,
    this.inStock = true,
    this.calories,
    this.prepTimeMinutes,
    this.tags = const [],
  });
  final String id, name, categoryId, restaurantId, description, image;
  final int price;
  final bool active;
  final int? oldPrice;
  final int stockQuantity;
  final String unit;
  final bool isFeatured, inStock;
  final int? calories, prepTimeMinutes;
  final List<String> tags;
}

/// The signed-in merchant's own shop: what GET /restaurant/profile returns and
/// what PATCH /restaurant/profile edits.
class RestaurantProfile {
  const RestaurantProfile({
    required this.restaurantName,
    required this.email,
    required this.address,
    required this.city,
    required this.image,
    required this.deliveryFee,
    required this.deliveryMinutes,
    required this.isOpen,
  });
  final String restaurantName, email, address, city, image;
  final int deliveryFee, deliveryMinutes;
  final bool isOpen;

  static RestaurantProfile? fromJson(Object? value) {
    if (value is! Map) return null;
    final account = value['account'];
    final shop = value['restaurant'];
    final shopRow = shop is Map ? shop : const <Object?, Object?>{};
    final accountRow = account is Map ? account : const <Object?, Object?>{};
    final name = shopRow['name'] ?? accountRow['restaurantName'];
    if (name is! String || name.isEmpty) return null;
    int number(Object? raw, int fallback) =>
        raw is num ? raw.toInt() : fallback;
    String word(Object? raw) => raw is String ? raw : '';
    return RestaurantProfile(
      restaurantName: name,
      email: word(accountRow['email']),
      address: word(shopRow['address']),
      city: word(shopRow['city']),
      image: word(shopRow['image']),
      deliveryFee: number(shopRow['deliveryFeeEgp'], 0),
      deliveryMinutes: number(shopRow['deliveryMinutes'], 30),
      isOpen: shopRow['isOpen'] != false,
    );
  }
}

class RestaurantProfileDraft {
  const RestaurantProfileDraft({
    required this.restaurantName,
    required this.address,
    required this.image,
    required this.deliveryFee,
    required this.deliveryMinutes,
    required this.isOpen,
  });
  final String restaurantName, address, image;
  final int deliveryFee, deliveryMinutes;
  final bool isOpen;

  Map<String, Object?> toJson() => {
    'restaurantName': restaurantName,
    'address': address,
    'image': image,
    'deliveryFeeEgp': deliveryFee,
    'deliveryMinutes': deliveryMinutes,
    'isOpen': isOpen,
  };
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
  Future<PosOrderPage> loadOrders({String? status, int page, int pageSize});
  Future<PosOrderCounts> loadOrderCounts();
  Future<PosOrder> loadOrder(String id);
  Future<PosOrder> setOrderStatus(String id, String status);
  RestaurantAccount? get account;
  Future<Catalog> load();
  Future<RestaurantAccount> signIn(String email, String password);
  Future<RestaurantAccount> register(
    String restaurantName,
    String email,
    String password,
  );
  Future<RestaurantAccount?> restore();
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
  Future<RestaurantProfile> loadProfile();
  Future<RestaurantProfile> saveProfile(RestaurantProfileDraft draft);
  Future<String> uploadImage(List<int> bytes, String filename, String mimeType);
}
