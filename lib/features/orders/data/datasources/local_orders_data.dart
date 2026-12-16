import '../../../../core/constants/app_assets.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/orders_feed.dart';

abstract final class LocalOrdersData {
  static const OrdersFeed orders = OrdersFeed(
    active: <Order>[],
    past: <Order>[
      Order(
        id: 'order-1832',
        number: '1832',
        restaurantName: 'Pizza 31',
        image: AppAssets.orderPizza,
        totalEgp: 1040,
        status: OrderStatus.delivered,
      ),
      Order(
        id: 'order-1817',
        number: '1817',
        restaurantName: 'Grilled Chicken',
        image: AppAssets.orderChicken,
        totalEgp: 1350,
        status: OrderStatus.delivered,
      ),
      Order(
        id: 'order-1802',
        number: '1802',
        restaurantName: 'Chicken Shawarma',
        image: AppAssets.orderShawarma,
        totalEgp: 820,
        status: OrderStatus.delivered,
      ),
    ],
  );
}
