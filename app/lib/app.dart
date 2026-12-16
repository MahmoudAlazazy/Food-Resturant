import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_strings.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/widgets/app_frame.dart';
import 'core/widgets/app_scroll_behavior.dart';
import 'features/auth/domain/entities/auth_user.dart';
import 'features/auth/presentation/state/auth_providers.dart';
import 'features/cart/presentation/state/cart_providers.dart';
import 'features/favorites/presentation/state/favorites_providers.dart';
import 'features/orders/presentation/state/orders_providers.dart';
import 'features/profile/presentation/state/profile_providers.dart';

/// The app's navigator. A session that ends on any screen has to be able to
/// leave that screen, and the widgets that notice are not the ones routing.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class MadarFoodApp extends ConsumerWidget {
  const MadarFoodApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Signing out, or a token the API refused, leaves nothing of the account
    // behind in memory. Signing in as someone else must drop the previous
    // shopper's cart, orders and profile too, or the new account opens on the
    // old one's data until it is refetched.
    ref.listen<String?>(
      sessionUserProvider.select((AuthUser? user) => user?.email),
      (String? wasEmail, String? email) {
        if (wasEmail == email) {
          return;
        }
        ref.invalidate(cartProvider);
        ref.invalidate(favoritesProvider);
        ref.invalidate(favoriteDishIdsProvider);
        ref.invalidate(profileProvider);
        ref.invalidate(ordersProvider);
      },
    );
    // The API refused the saved token, or the shopper signed out: either way
    // there is no session left to show, so the sign in screen replaces whatever
    // was open instead of leaving a screen waiting on data it will never get.
    ref.listen<bool>(signedInProvider, (bool? was, bool now) {
      if (was != true || now) {
        return;
      }
      appNavigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (Route<dynamic> route) => false,
      );
    });
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      scrollBehavior: const AppScrollBehavior(),
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (BuildContext context, Widget? child) =>
          AppFrame(child: child ?? const SizedBox.shrink()),
    );
  }
}
