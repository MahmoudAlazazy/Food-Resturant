import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/place_order_line.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/local_checkout_data.dart';

/// Places orders locally until the API is connected.
class LocalCheckoutRepository implements CheckoutRepository {
  const LocalCheckoutRepository();

  @override
  Future<CheckoutOptions> options() async => LocalCheckoutData.options;

  @override
  Future<String> placeOrder({required List<PlaceOrderLine> lines}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return '1833';
  }
}
