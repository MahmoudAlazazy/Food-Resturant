import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madar_food/core/di/repository_providers.dart';
import 'package:madar_food/core/errors/app_failure.dart';
import 'package:madar_food/core/network/api_client.dart';
import 'package:madar_food/features/orders/data/repositories/api_orders_repository.dart';
import 'package:madar_food/features/orders/domain/entities/order.dart';
import 'package:madar_food/features/orders/domain/entities/orders_feed.dart';
import 'package:madar_food/features/orders/domain/repositories/orders_repository.dart';
import 'package:madar_food/features/orders/presentation/pages/order_detail_page.dart';
import 'package:material_ui/material_ui.dart';

const Order _preparing = Order(
  id: 'order-1',
  number: '1836',
  restaurantName: 'Pizza 31',
  image: 'assets/images/order_pizza.jpg',
  totalEgp: 3010,
  status: OrderStatus.preparing,
);

const Order _onTheWay = Order(
  id: 'order-2',
  number: '1837',
  restaurantName: 'Pizza 31',
  image: 'assets/images/order_pizza.jpg',
  totalEgp: 1040,
  status: OrderStatus.onTheWay,
);

/// Stands in for the API: keeps one order and moves it to cancelled.
class _FakeOrders implements OrdersRepository {
  _FakeOrders(this.order);

  Order order;
  String? cancelledId;

  @override
  Future<OrdersFeed> fetchOrders() async => OrdersFeed(
    active: order.isActive ? <Order>[order] : <Order>[],
    past: order.isActive ? <Order>[] : <Order>[order],
  );

  @override
  Future<Order> cancel(String id) async {
    cancelledId = id;
    order = Order(
      id: order.id,
      number: order.number,
      restaurantName: order.restaurantName,
      image: order.image,
      totalEgp: order.totalEgp,
      status: OrderStatus.cancelled,
    );
    return order;
  }
}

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

Future<_FakeOrders> _pump(WidgetTester tester, Order order) async {
  _ignoreOverflow();
  final _FakeOrders repository = _FakeOrders(order);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ordersRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(home: OrderDetailPage(order: order)),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('the cancel button asks before it touches the order', (
    WidgetTester tester,
  ) async {
    final _FakeOrders repository = await _pump(tester, _preparing);

    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel this order?'), findsOneWidget);

    await tester.tap(find.text('Keep order'));
    await tester.pumpAndSettle();

    expect(repository.cancelledId, isNull);
    expect(find.text('Preparing'), findsOneWidget);
  });

  testWidgets('confirming cancels the order and the screen shows it', (
    WidgetTester tester,
  ) async {
    final _FakeOrders repository = await _pump(tester, _preparing);

    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel order').last);
    await tester.pumpAndSettle();

    expect(repository.cancelledId, 'order-1');
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Cancel order'), findsNothing);
  });

  testWidgets('an order on its way has no cancel button', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _onTheWay);

    expect(find.text('Cancel order'), findsNothing);
    expect(find.text('On the way'), findsOneWidget);
  });

  test('a cancelled order is listed under Past, not Active', () async {
    final ApiOrdersRepository repository = ApiOrdersRepository(
      ApiClient(
        client: MockClient((http.Request request) async {
          expect(request.url.path, '/api/user/orders');
          return http.Response(
            '{"data":[{"id":"order-1","status":"cancelled"},'
            '{"id":"order-2","status":"preparing"}]}',
            200,
          );
        }),
        baseUrl: 'https://api.test/api',
      ),
    );

    final OrdersFeed feed = await repository.fetchOrders();

    expect(feed.past.map((Order order) => order.id), <String>['order-1']);
    expect(feed.active.map((Order order) => order.id), <String>['order-2']);
  });

  test('the API refusing the cancel surfaces its message', () async {
    final ApiOrdersRepository repository = ApiOrdersRepository(
      ApiClient(
        client: MockClient((http.Request request) async {
          expect(request.url.path, '/api/user/orders/order-9/cancel');
          expect(request.method, 'POST');
          return http.Response(
            '{"error":{"code":"order_not_cancellable",'
            '"message":"An order that is on_the_way can no longer be cancelled"}}',
            409,
          );
        }),
        baseUrl: 'https://api.test/api',
      ),
    );

    expect(
      repository.cancel('order-9'),
      throwsA(
        isA<DataFailure>().having(
          (DataFailure failure) => failure.message,
          'message',
          'An order that is on_the_way can no longer be cancelled',
        ),
      ),
    );
  });
}
