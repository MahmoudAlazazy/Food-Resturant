/// Where the order is delivered.
class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.line,
    required this.city,
    required this.isDefault,
  });

  final String id;
  final String label;
  final String line;
  final String city;
  final bool isDefault;
}
