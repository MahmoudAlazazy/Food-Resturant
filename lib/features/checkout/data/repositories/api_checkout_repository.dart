import '../../../../core/network/api_client.dart';
import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/place_order_line.dart';
import '../../domain/repositories/checkout_repository.dart';

/// Addresses, cards and order placement from the API.
class ApiCheckoutRepository implements CheckoutRepository {
  const ApiCheckoutRepository(this._client);

  final ApiClient _client;

  @override
  Future<CheckoutOptions> options() async {
    // The addresses come from their own feature, so checkout only asks for the
    // cards it has to offer.
    final Map<String, dynamic> payments = await _client.get(
      '/me/payment-methods',
    );
    return CheckoutOptions(
      payments: (payments['items'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> json) => PaymentMethod(
              id: json['id'] as String? ?? '',
              brand: json['brand'] as String? ?? '',
              last4: json['last4'] as String? ?? '',
              isDefault: json['isDefault'] as bool? ?? false,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<String> placeOrder({required List<PlaceOrderLine> lines}) async {
    final Map<String, dynamic> json = await _client.post('/orders', <String, dynamic>{
      'items': lines.map((PlaceOrderLine line) => line.toJson()).toList(),
    });
    return (json['id'] as String? ?? '').replaceFirst('order-', '');
  }

  @override
  Future<void> addPaymentMethod({
    required String brand,
    String last4 = '',
  }) async {
    await _client.post('/me/payment-methods', <String, dynamic>{
      'brand': brand,
      'last4': last4,
    });
  }

}
