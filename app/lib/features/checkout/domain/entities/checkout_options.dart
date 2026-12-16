import 'payment_method.dart';

/// The cards offered at checkout.
class CheckoutOptions {
  const CheckoutOptions({required this.payments});

  final List<PaymentMethod> payments;
}
