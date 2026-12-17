import '../../../../core/network/api_client.dart';
import '../../domain/cart_state.dart';
import '../../domain/repositories/cart_repository.dart';

/// Keeps the cart on the API: prices come back from the catalog, so the app
/// never sends an amount the server has to trust.
class ApiCartRepository implements CartRepository {
  const ApiCartRepository(this._client);

  final ApiClient _client;

  @override
  Future<CartState?> fetch() async {
    final Map<String, dynamic> json = await _client.get('/user/cart');
    return CartState(
      lines: _lines(json['lines']),
      deliveryFeeEgp: (json['deliveryFeeEgp'] as num?)?.toInt() ?? 0,
      restaurantId: json['restaurantId'] as String? ?? '',
      restaurantName: json['restaurantName'] as String? ?? '',
    );
  }

  @override
  Future<void> save(CartState cart) async {
    await _client.put('/user/cart', <String, dynamic>{
      'lines': <Map<String, dynamic>>[
        for (final CartLine line in cart.lines)
          <String, dynamic>{
            'dishId': line.dishId,
            'size': line.sizeLabel,
            'variant': line.variantLabel,
            'quantity': line.quantity,
          },
      ],
    });
  }

  List<CartLine> _lines(Object? value) {
    if (value is! List) {
      return <CartLine>[];
    }
    return value
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> json) {
          final String dishId = json['dishId'] as String? ?? '';
          return CartLine(
            dishId: dishId,
            restaurantId: json['restaurantId'] as String? ?? '',
            name: json['name'] as String? ?? '',
            // The line carries the same photo the dish page does. An empty one
            // means the dish has no photo at all, and the tile draws its
            // neutral placeholder instead of borrowing another dish's picture.
            image: (json['image'] as String? ?? '').trim(),
            sizeLabel: json['size'] as String? ?? '',
            variantLabel: json['variant'] as String? ?? '',
            unitPriceEgp: (json['unitPriceEgp'] as num?)?.toInt() ?? 0,
            originalUnitPriceEgp:
                (json['originalUnitPriceEgp'] as num?)?.toInt(),
            discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 0,
            quantity: (json['quantity'] as num?)?.toInt() ?? 1,
          );
        })
        .toList();
  }
}
