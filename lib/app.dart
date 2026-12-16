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

class MadarFoodApp extends ConsumerWidget {
  const MadarFoodApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Signing out, or a token the API refused, leaves nothing of the account
    // behind in memory. Signing in as someone else must drop the previous
    // shopper's cart, orders and profile too, or the new account opens on the
    // old one's data until it is refetched.
    ref.listen<String?>(
      sessionUserProvider.select((AuthUser? user) => user?.id),
      (String? wasUserId, String? userId) {
        if (wasUserId == userId) {
          return;
        }
        ref.invalidate(cartProvider);
        ref.invalidate(favoritesProvider);
        ref.invalidate(favoriteDishIdsProvider);
        ref.invalidate(profileProvider);
        ref.invalidate(ordersProvider);
      },
    );
    return MaterialApp(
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
