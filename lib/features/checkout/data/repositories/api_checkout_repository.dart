import '../../../../core/network/api_client.dart';
import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/delivery_address.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/place_order_line.dart';
import '../../domain/repositories/checkout_repository.dart';

/// Addresses, cards and order placement from the API.
class ApiCheckoutRepository implements CheckoutRepository {
  const ApiCheckoutRepository(this._client);

  final ApiClient _client;

  @override
  Future<CheckoutOptions> options() async {
    final Map<String, dynamic> addresses = await _client.get('/me/addresses');
    final Map<String, dynamic> payments = await _client.get(
      '/me/payment-methods',
    );
    return CheckoutOptions(
      addresses: (addresses['items'] as List<dynamic>? ?? <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> json) => DeliveryAddress(
              id: json['id'] as String? ?? '',
              label: json['label'] as String? ?? '',
              line: json['line'] as String? ?? '',
              city: json['city'] as String? ?? '',
              isDefault: json['isDefault'] as bool? ?? false,
            ),
          )
          .toList(),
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
  Future<void> addAddress({
    required String label,
    required String line,
    required String city,
  }) async {
    await _client.post('/me/addresses', <String, dynamic>{
      'label': label,
      'line': line,
      'city': city,
    });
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
