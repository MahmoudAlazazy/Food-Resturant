import 'order.dart';

/// The active and past tabs of the orders screen.
class OrdersFeed {
  const OrdersFeed({
    required this.active,
    required this.past,
  });

  final List<Order> active;
  final List<Order> past;
}
