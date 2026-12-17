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

/// What the Settings screen asks of the API, kept apart from the catalog so a
/// screen only depends on the calls it makes.
abstract interface class RestaurantProfileGateway {
  Future<RestaurantProfile> loadProfile();
  Future<RestaurantProfile> saveProfile(RestaurantProfileDraft draft);
}
