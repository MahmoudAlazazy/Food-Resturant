/// One past or active order.
class Order {
  const Order({
    required this.id,
    required this.number,
    required this.restaurantName,
    required this.image,
    required this.totalDzd,
    required this.isDelivered,
  });

  final String id;
  final String number;
  final String restaurantName;
  final String image;
  final int totalDzd;
  final bool isDelivered;
}
