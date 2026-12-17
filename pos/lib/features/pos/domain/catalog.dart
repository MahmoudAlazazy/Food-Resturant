import '../data/local_image.dart';
import 'menu_import.dart';
import 'orders.dart';
import 'restaurant_profile.dart';

export 'restaurant_profile.dart';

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

class MenuCategory {
  const MenuCategory(
    this.id,
    this.name, {
    required this.icon,
    this.image = '',
    this.description = '',
    this.active = true,
  });
  final String id, name, icon, image, description;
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

class Catalog {
  const Catalog(
    this.products,
    this.categories, {
    this.categoryMetadata = false,
  });
  final List<Product> products;
  final List<MenuCategory> categories;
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

abstract interface class CatalogRepository
    implements RestaurantProfileGateway {
  bool get isAdmin;
  Future<PosOrderPage> loadOrders({String? status, int page, int pageSize});
  Future<PosOrderCounts> loadOrderCounts();
  Future<PosOrder> loadOrder(String id);
  Future<PosOrder> setOrderStatus(String id, String status);
  RestaurantAccount? get account;
  Future<Catalog> load();
  Future<RestaurantAccount> signIn(
    String email,
    String password, {
    bool remember,
  });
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
  Future<String> uploadImage(List<int> bytes, String filename, String mimeType);

  /// Reads photographed menu pages into a draft. Writes nothing.
  Future<MenuDraft> extractMenu(List<LocalImage> pages);

  /// Writes the reviewed draft through the catalogue's own import call.
  Future<MenuImportResult> importMenu(List<MenuCategoryDraft> categories);
}
