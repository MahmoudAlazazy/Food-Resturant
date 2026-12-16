import 'package:material_ui/material_ui.dart';

import '../../features/main/presentation/main_tab.dart';
import '../../features/main/presentation/pages/main_shell_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/orders/presentation/pages/order_delivered_page.dart';
import '../../features/orders/presentation/pages/your_orders_page.dart';
import '../../features/product/presentation/pages/product_detail_page.dart';
import '../../features/restaurants/presentation/pages/restaurant_detail_page.dart';
import '../../features/restaurants/presentation/pages/restaurants_page.dart';
import 'app_routes.dart';

/// Central route table. Screens that need data receive it through the route
/// arguments so no screen reaches into another feature.
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.main:
        return _page(
          MainShellPage(initialTab: _mainTab(settings.arguments)),
          settings,
        );
      case AppRoutes.mainExplore:
        return _page(
          const MainShellPage(initialTab: MainTab.explore),
          settings,
        );
      case AppRoutes.mainFavorites:
        return _page(
          const MainShellPage(initialTab: MainTab.favorites),
          settings,
        );
      case AppRoutes.mainCart:
        return _page(
          const MainShellPage(initialTab: MainTab.cart),
          settings,
        );
      case AppRoutes.mainProfile:
        return _page(
          const MainShellPage(initialTab: MainTab.profile),
          settings,
        );
      case AppRoutes.product:
        return _page(
          ProductDetailPage(dishId: _stringArgument(settings, 'margherita')),
          settings,
        );
      case AppRoutes.restaurants:
        return _page(const RestaurantsPage(), settings);
      case AppRoutes.restaurant:
        return _page(
          RestaurantDetailPage(
            restaurantId: _stringArgument(settings, 'pizza-31'),
          ),
          settings,
        );
      case AppRoutes.orders:
        return _page(const YourOrdersPage(), settings);
      case AppRoutes.orderDelivered:
        return _page(const OrderDeliveredPage(), settings);
      case AppRoutes.onboarding:
      default:
        return _page(const OnboardingPage(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _page(
    Widget child,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<dynamic>(
      builder: (BuildContext context) => child,
      settings: settings,
    );
  }

  static String _stringArgument(RouteSettings settings, String fallback) {
    final Object? arguments = settings.arguments;
    return arguments is String ? arguments : fallback;
  }

  static MainTab _mainTab(Object? arguments) {
    if (arguments is MainTab) {
      return arguments;
    }
    return MainTab.home;
  }
}
