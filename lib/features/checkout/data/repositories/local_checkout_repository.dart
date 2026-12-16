import '../../domain/entities/checkout_options.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/local_checkout_data.dart';

/// Places orders locally until the API is connected.
class LocalCheckoutRepository implements CheckoutRepository {
  const LocalCheckoutRepository();

  @override
  CheckoutOptions options() => LocalCheckoutData.options;

  @override
  Future<String> placeOrder({
    required int totalDzd,
    required int itemCount,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return '1833';
  }
}
