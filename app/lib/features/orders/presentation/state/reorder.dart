import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cart/domain/cart_state.dart';
import '../../../cart/presentation/state/cart_providers.dart';
import '../../../catalog/data/datasources/catalog_image_map.dart';
import '../../domain/entities/order.dart';

/// Puts a past order's dishes back in the cart, priced as they were placed.
/// Returns false when the order carries no lines to repeat.
bool reorderOrder(WidgetRef ref, Order order) {
  if (!order.canReorder) {
    return false;
  }
  ref.read(cartProvider.notifier).addAll(
        order.items
            .map(
              (OrderItem item) => CartLine(
                dishId: item.dishId,
                restaurantId: order.restaurantId,
                name: item.name,
                image: CatalogImageMap.dish(item.dishId),
                sizeLabel: item.size,
                variantLabel: item.variant,
                unitPriceEgp: item.unitPriceEgp,
                originalUnitPriceEgp: item.originalUnitPriceEgp,
                discountPercent: item.discountPercent,
                quantity: item.quantity,
              ),
            )
            .toList(),
      );
  return true;
}
