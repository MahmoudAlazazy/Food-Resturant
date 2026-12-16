/// A saved way to pay.
class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.brand,
    required this.last4,
    required this.isDefault,
  });

  final String id;
  final String brand;
  final String last4;
  final bool isDefault;
}
