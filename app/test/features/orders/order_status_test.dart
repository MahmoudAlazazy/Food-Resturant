import 'package:flutter_test/flutter_test.dart';

import 'package:madar_food/features/orders/domain/entities/order.dart';

void main() {
  test('the API status decides what the app shows', () {
    expect(OrderStatus.fromApi('preparing'), OrderStatus.preparing);
    expect(OrderStatus.fromApi('on_the_way'), OrderStatus.onTheWay);
    expect(OrderStatus.fromApi('delivered'), OrderStatus.delivered);
  });

  test('a cancelled order keeps its own status', () {
    expect(OrderStatus.fromApi('cancelled'), OrderStatus.cancelled);
    const Order cancelled = Order(
      id: 'order-3',
      number: '3',
      restaurantName: 'Pizza 31',
      image: '',
      totalEgp: 840,
      status: OrderStatus.cancelled,
    );
    expect(cancelled.isDelivered, isFalse);
  });

  test('an unknown status is treated as preparing, never as delivered', () {
    expect(OrderStatus.fromApi('shipped'), OrderStatus.preparing);
    expect(OrderStatus.fromApi(null), OrderStatus.preparing);
  });

  test('only the delivered status marks an order as delivered', () {
    const Order delivered = Order(
      id: 'order-1',
      number: '1',
      restaurantName: 'Pizza 31',
      image: '',
      totalEgp: 840,
      status: OrderStatus.delivered,
    );
    const Order onTheWay = Order(
      id: 'order-2',
      number: '2',
      restaurantName: 'Pizza 31',
      image: '',
      totalEgp: 840,
      status: OrderStatus.onTheWay,
    );
    expect(delivered.isDelivered, isTrue);
    expect(onTheWay.isDelivered, isFalse);
  });
}
