import 'delivery_address.dart';
import 'payment_method.dart';

/// The saved addresses and cards offered at checkout.
class CheckoutOptions {
  const CheckoutOptions({required this.addresses, required this.payments});

  final List<DeliveryAddress> addresses;
  final List<PaymentMethod> payments;
}
