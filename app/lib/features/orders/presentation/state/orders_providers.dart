import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/orders_feed.dart';
import '../../domain/usecases/get_orders.dart';

/// The order as the feed now has it, or the copy the screen opened with while
/// the feed is still loading.
Order latestOrder(OrdersFeed? feed, Order fallback) {
  if (feed == null) {
    return fallback;
  }
  for (final Order order in <Order>[...feed.active, ...feed.past]) {
    if (order.id == fallback.id) {
      return order;
    }
  }
  return fallback;
}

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
