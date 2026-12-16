import '../../../../core/constants/app_assets.dart';
import '../../domain/cart_state.dart';

/// The cart the reference design shows.
abstract final class LocalCartData {
  static const int deliveryFeeDzd = 200;

  static const List<CartLine> lines = <CartLine>[
    CartLine(
      dishId: 'margherita',
      name: 'Margherita',
      image: AppAssets.dishMargherita,
      sizeLabel: 'Small',
      variantLabel: 'Classic',
      unitPriceDzd: 640,
      quantity: 1,
    ),
    CartLine(
      dishId: 'grilled-chicken',
      name: 'Grilled Chicken',
      image: AppAssets.orderChicken,
      sizeLabel: 'Regular',
      variantLabel: 'Spicy',
      unitPriceDzd: 1350,
      quantity: 1,
    ),
    CartLine(
      dishId: 'chicken-shawarma',
      name: 'Chicken Shawarma',
      image: AppAssets.orderShawarma,
      sizeLabel: '',
      variantLabel: 'Classic',
      unitPriceDzd: 820,
      quantity: 1,
    ),
  ];
}
