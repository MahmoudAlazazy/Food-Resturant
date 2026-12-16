import 'dish.dart';
import 'dish_size.dart';

/// Everything the product screen renders.
class ProductDetail {
  const ProductDetail({
    required this.dish,
    required this.heroImage,
    required this.gallery,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantImage,
    required this.address,
    required this.preparationMinutes,
    required this.cuisine,
    required this.sizes,
  });

  final Dish dish;
  final String heroImage;
  final List<String> gallery;
  final String restaurantId;
  final String restaurantName;
  final String restaurantImage;
  final String address;
  final int preparationMinutes;
  final String cuisine;
  final List<DishSize> sizes;
}
