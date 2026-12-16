import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../domain/entities/orders_feed.dart';
import '../../domain/usecases/get_orders.dart';

enum OrdersTab { active, past }

final getOrdersUseCaseProvider = Provider<GetOrders>(
  (ref) => GetOrders(ref.watch(ordersRepositoryProvider)),
);

final ordersProvider = FutureProvider<OrdersFeed>(
  (ref) => ref.watch(getOrdersUseCaseProvider)(),
);

final ordersTabProvider = NotifierProvider<OrdersTabNotifier, OrdersTab>(
  OrdersTabNotifier.new,
);

class OrdersTabNotifier extends Notifier<OrdersTab> {
  @override
  OrdersTab build() => OrdersTab.past;

  void select(OrdersTab tab) => state = tab;
}
