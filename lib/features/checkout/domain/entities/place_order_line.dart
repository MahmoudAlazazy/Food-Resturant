/// One line sent with the order.
class PlaceOrderLine {
  const PlaceOrderLine({
    required this.dishId,
    required this.size,
    required this.quantity,
  });

  final String dishId;
  final String size;
  final int quantity;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'dishId': dishId,
    'size': size,
    'quantity': quantity,
  };
}
