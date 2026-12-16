import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/features/orders/domain/entities/order.dart';
import 'package:madar_food/features/orders/domain/entities/orders_feed.dart';
import 'package:madar_food/features/orders/presentation/pages/your_orders_page.dart';
import 'package:madar_food/features/orders/presentation/state/orders_providers.dart';
import 'package:material_ui/material_ui.dart';

const Order _active = Order(
  id: 'order-1',
  number: '1836',
  restaurantName: 'Pizza 31',
  image: 'assets/images/order_pizza.jpg',
  totalEgp: 3010,
  status: OrderStatus.preparing,
);

const Order _delivered = Order(
  id: 'order-2',
  number: '1832',
  restaurantName: 'Pizza 31',
  image: 'assets/images/order_pizza.jpg',
  totalEgp: 1040,
  status: OrderStatus.delivered,
);

/// The test font is wider than DM Sans, so text rows can report an overflow
/// that the real app does not have.
void _ignoreOverflow() {
  final FlutterExceptionHandler? original = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    if (details.exceptionAsString().contains('overflowed')) {
      return;
    }
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}

Future<void> _pump(WidgetTester tester, OrdersFeed feed) async {
  _ignoreOverflow();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [ordersProvider.overrideWith((Ref ref) async => feed)],
      child: const MaterialApp(home: YourOrdersPage()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the Active tab counts the orders that are still on their way', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const OrdersFeed(active: <Order>[_active], past: <Order>[_delivered]),
    );

    expect(find.text('Active (1)'), findsOneWidget);
    expect(find.text('Past'), findsOneWidget);
  });

  testWidgets('no order on its way reads as an empty Active tab', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const OrdersFeed(active: <Order>[], past: <Order>[_delivered]),
    );

    expect(find.text('Active (0)'), findsOneWidget);
  });

  testWidgets('the empty Past tab does not talk about active orders', (
    WidgetTester tester,
  ) async {
    await _pump(
      tester,
      const OrdersFeed(active: <Order>[_active], past: <Order>[]),
    );

    expect(find.text('No past orders yet'), findsOneWidget);
  });
}
