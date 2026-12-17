import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/account/presentation/pages/help_page.dart';
import '../../features/account/presentation/pages/payment_methods_page.dart';
import '../../features/account/presentation/pages/settings_page.dart';
import '../../features/addresses/presentation/pages/add_address_page.dart';
import '../../features/addresses/presentation/pages/addresses_page.dart';
import '../../features/auth/presentation/pages/auth_success_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/verify_code_page.dart';
import '../../features/auth/presentation/state/pending_auth_flow.dart';
import '../../features/catalog/domain/entities/dishes_scope.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/dishes/presentation/pages/categories_page.dart';
import '../../features/dishes/presentation/pages/dishes_list_page.dart';
import '../../features/home/presentation/pages/offers_page.dart';
import '../../features/main/presentation/main_tab.dart';
import '../../features/main/presentation/pages/main_shell_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/orders/domain/entities/order.dart';
import '../../features/orders/presentation/pages/order_delivered_page.dart';
import '../../features/orders/presentation/pages/order_detail_page.dart';
import '../../features/orders/presentation/pages/order_placed_page.dart';
import '../../features/orders/presentation/pages/your_orders_page.dart';
import '../../features/product/presentation/pages/product_detail_page.dart';
import '../../features/profile/presentation/pages/profile_details_page.dart';
import '../../features/restaurants/presentation/pages/restaurant_detail_page.dart';
import '../../features/restaurants/presentation/pages/restaurants_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/secondary_button.dart';
import 'app_navigator.dart';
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
        return _page(const _VerifyCodeRoute(), settings);
      case AppRoutes.resetPassword:
        return _page(_ResetPasswordRoute(args: _resetArgs(settings)), settings);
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
      // The plain names a person types in a link. The address bar is read
      // twice on web - once before the app starts and once by the platform as
      // it opens - so the name has to open the screen whichever way it arrives
      // instead of falling through to the intro carousel.
      case '/home':
      case '/explore':
        return _page(
          const MainShellPage(initialTab: MainTab.explore),
          settings,
        );
      case '/favorites':
        return _page(
          const MainShellPage(initialTab: MainTab.favorites),
          settings,
        );
      case '/cart':
        return _page(
          const MainShellPage(initialTab: MainTab.cart),
          settings,
        );
      case '/profile':
        return _page(
          const MainShellPage(initialTab: MainTab.profile),
          settings,
        );
      case AppRoutes.product:
        return _page(
          ProductDetailPage(dishId: _stringArgument(settings, 'margherita')),
          settings,
        );
      case AppRoutes.dishes:
        return _page(
          DishesListPage(
            scope: settings.arguments is DishesScope
                ? settings.arguments! as DishesScope
                : const DishesScope(title: AppStrings.dishes),
          ),
          settings,
        );
      case AppRoutes.categories:
        return _page(const CategoriesPage(), settings);
      case AppRoutes.offers:
        return _page(const OffersPage(), settings);
      case AppRoutes.search:
        return _page(const SearchPage(), settings);
      case AppRoutes.restaurants:
        return _page(
          RestaurantsPage(
            cuisine: settings.arguments is String
                ? settings.arguments! as String
                : null,
          ),
          settings,
        );
      case AppRoutes.restaurant:
        return _page(
          RestaurantDetailPage(
            restaurantId: _stringArgument(settings, 'pizza-31'),
          ),
          settings,
        );
      case AppRoutes.orders:
        return _page(const YourOrdersPage(), settings);
      case AppRoutes.checkout:
        return _page(const CheckoutPage(), settings);
      case AppRoutes.orderPlaced:
        return _page(_OrderPlacedRoute(args: _placedArgs(settings)), settings);
      case AppRoutes.orderDetail:
        return _page(
          OrderDetailPage(
            order: settings.arguments is Order
                ? settings.arguments! as Order
                : null,
            orderId: settings.arguments is String
                ? settings.arguments! as String
                : '',
          ),
          settings,
        );
      case AppRoutes.addresses:
        return _page(const AddressesPage(), settings);
      case AppRoutes.addAddress:
        return _page(const AddAddressPage(), settings);
      case AppRoutes.paymentMethods:
        return _page(const PaymentMethodsPage(), settings);
      case AppRoutes.profileDetails:
        return _page(const ProfileDetailsPage(), settings);
      case AppRoutes.help:
        return _page(const HelpPage(), settings);
      case AppRoutes.settings:
        return _page(const SettingsPage(), settings);
      case AppRoutes.orderDelivered:
        return _page(
          OrderDeliveredPage(number: _stringArgument(settings, '')),
          settings,
        );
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
    return const ResetPasswordArgs(email: '', code: '');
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

  /// The confirmation exists only for an order this session just placed. A
  /// screen opened from a link has no order, so it says so instead of drawing
  /// a number and a total nobody placed.
  static OrderPlacedArgs? _placedArgs(RouteSettings settings) {
    final Object? arguments = settings.arguments;
    return arguments is OrderPlacedArgs ? arguments : null;
  }



  static MainTab _mainTab(Object? arguments) {
    if (arguments is MainTab) {
      return arguments;
    }
    return MainTab.home;
  }
}

/// The code screen only exists inside a flow the shopper started: with nothing
/// pending there is no address to name, so it returns to the entry point.
class _VerifyCodeRoute extends ConsumerWidget {
  const _VerifyCodeRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String email = ref.watch(pendingEmailProvider);
    if (email.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
          AppRoutes.login,
          (Route<dynamic> route) => false,
        );
      });
      return const _BlankPage();
    }
    return VerifyCodePage(email: email);
  }
}

/// The same rule for the last step: no address from this session, no screen.
class _ResetPasswordRoute extends ConsumerWidget {
  const _ResetPasswordRoute({required this.args});

  final ResetPasswordArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String email = ref.watch(pendingEmailProvider);
    if (email.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
          AppRoutes.login,
          (Route<dynamic> route) => false,
        );
      });
      return const _BlankPage();
    }
    return ResetPasswordPage(args: args);
  }
}

/// The confirmation screen, or the truth when there is no order behind it.
class _OrderPlacedRoute extends StatelessWidget {
  const _OrderPlacedRoute({required this.args});

  final OrderPlacedArgs? args;

  @override
  Widget build(BuildContext context) {
    final OrderPlacedArgs? placed = args;
    if (placed != null) {
      return OrderPlacedPage(args: placed);
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            children: <Widget>[
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.14),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  size: 44,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              const Text(
                AppStrings.orderPlacedEmptyTitle,
                textAlign: TextAlign.center,
                style: AppTypography.display,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.orderPlacedEmptyBody,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(height: 1.5),
              ),
              const Spacer(),
              SecondaryButton(
                label: AppStrings.backToHome,
                onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.main,
                  (Route<dynamic> route) => false,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nothing to draw for the one frame before the redirect lands.
class _BlankPage extends StatelessWidget {
  const _BlankPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(backgroundColor: AppColors.background);
  }
}
