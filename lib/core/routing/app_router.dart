import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/pages/auth_success_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/verify_code_page.dart';
import '../../features/main/presentation/main_tab.dart';
import '../../features/main/presentation/pages/main_shell_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/orders/presentation/pages/order_delivered_page.dart';
import '../../features/orders/presentation/pages/your_orders_page.dart';
import '../../features/product/presentation/pages/product_detail_page.dart';
import '../../features/restaurants/presentation/pages/restaurant_detail_page.dart';
import '../../features/restaurants/presentation/pages/restaurants_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../constants/app_strings.dart';
import 'app_routes.dart';

/// Central route table. Screens that need data receive it through the route
/// arguments so no screen reaches into another feature.
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(const SplashPage(), settings);
      case AppRoutes.login:
        return _page(const LoginPage(), settings);
      case AppRoutes.register:
        return _page(const RegisterPage(), settings);
      case AppRoutes.forgotPassword:
        return _page(const ForgotPasswordPage(), settings);
      case AppRoutes.verifyCode:
        return _page(
          VerifyCodePage(
            email: _stringArgument(settings, AppStrings.demoAccountEmail),
          ),
          settings,
        );
      case AppRoutes.resetPassword:
        return _page(ResetPasswordPage(args: _resetArgs(settings)), settings);
      case AppRoutes.authSuccess:
        return _page(AuthSuccessPage(args: _successArgs(settings)), settings);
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

  static ResetPasswordArgs _resetArgs(RouteSettings settings) {
    final Object? arguments = settings.arguments;
    if (arguments is ResetPasswordArgs) {
      return arguments;
    }
    return const ResetPasswordArgs(
      email: AppStrings.demoAccountEmail,
      code: '',
    );
  }

  static AuthSuccessArgs _successArgs(RouteSettings settings) {
    final Object? arguments = settings.arguments;
    if (arguments is AuthSuccessArgs) {
      return arguments;
    }
    return const AuthSuccessArgs(
      title: AppStrings.successTitle,
      body: AppStrings.successRegisterBody,
      ctaLabel: AppStrings.successContinue,
      destination: AppRoutes.main,
    );
  }

  static MainTab _mainTab(Object? arguments) {
    if (arguments is MainTab) {
      return arguments;
    }
    return MainTab.home;
  }
}
