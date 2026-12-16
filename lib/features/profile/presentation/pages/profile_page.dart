import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../cart/presentation/state/cart_providers.dart';
import '../../../favorites/presentation/state/favorites_providers.dart';
import '../../domain/entities/profile_entry.dart';
import '../../domain/entities/user_profile.dart';
import '../state/profile_providers.dart';
import '../widgets/profile_menu_tile.dart';

/// Profile tab: the user card, the menu card and log out.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  static const ProfileEntry _logOutEntry = ProfileEntry(
    id: 'log-out',
    label: AppStrings.logOut,
    icon: ProfileEntryIcon.logOut,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int favoritesCount = ref.watch(favoritesProvider).length;
    final int cartCount = ref.watch(cartValueProvider).itemCount;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: AsyncView<UserProfile>(
          value: ref.watch(profileProvider),
          onRetry: () => ref.invalidate(profileProvider),
          builder: (UserProfile profile) => ListView(
            padding: const EdgeInsets.only(top: 12, bottom: 24),
            children: <Widget>[
              Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: <Widget>[
                    const Text(
                      AppStrings.profile,
                      style: AppTypography.screenTitle,
                    ),
                    const Spacer(),
                    CircleIconButton(
                      icon: Icons.settings_outlined,
                      size: 44,
                      background: AppColors.surfaceMuted,
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.settings),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: <Widget>[
                    ClipOval(
                      child: SizedBox(
                        width: 100,
                        height: 100,
                        child: AppImage(asset: profile.avatar),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            profile.name,
                            style: AppTypography.screenTitle.copyWith(
                              fontSize: 24,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.location_on,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: AppSpacing.xxs),
                              Text(profile.city, style: AppTypography.body),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 24,
                      color: AppColors.textPrimary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Padding(
                padding: AppSpacing.screen,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadii.card,
                  ),
                  child: Column(
                    children: <Widget>[
                      for (int index = 0;
                          index < profile.entries.length;
                          index++)
                        ProfileMenuTile(
                          entry: profile.entries[index],
                          showDivider: index < profile.entries.length - 1,
                          trailingCount: _countFor(
                            profile.entries[index],
                            favoritesCount: favoritesCount,
                            cartCount: cartCount,
                          ),
                          onTap: () =>
                              _onEntryTap(context, ref, profile.entries[index]),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: AppSpacing.screen,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadii.card,
                  ),
                  child: ProfileMenuTile(
                    entry: _logOutEntry,
                    showDivider: false,
                    onTap: () => _logOut(context, ref),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int? _countFor(
    ProfileEntry entry, {
    required int favoritesCount,
    required int cartCount,
  }) {
    switch (entry.icon) {
      case ProfileEntryIcon.favorites:
        return favoritesCount;
      case ProfileEntryIcon.cart:
        return cartCount;
      case ProfileEntryIcon.orders:
      case ProfileEntryIcon.addresses:
      case ProfileEntryIcon.payment:
      case ProfileEntryIcon.offers:
      case ProfileEntryIcon.help:
      case ProfileEntryIcon.logOut:
        return null;
    }
  }

  void _onEntryTap(
    BuildContext context,
    WidgetRef ref,
    ProfileEntry entry,
  ) {
    switch (entry.icon) {
      case ProfileEntryIcon.orders:
        Navigator.of(context).pushNamed(AppRoutes.orders);
      case ProfileEntryIcon.addresses:
        Navigator.of(context).pushNamed(AppRoutes.addresses);
      case ProfileEntryIcon.payment:
        Navigator.of(context).pushNamed(AppRoutes.paymentMethods);
      case ProfileEntryIcon.offers:
        Navigator.of(context).pushNamed(AppRoutes.main);
      case ProfileEntryIcon.help:
        Navigator.of(context).pushNamed(AppRoutes.help);
      case ProfileEntryIcon.favorites:
        Navigator.of(context).pushNamed(AppRoutes.mainFavorites);
      case ProfileEntryIcon.cart:
        Navigator.of(context).pushNamed(AppRoutes.mainCart);
      case ProfileEntryIcon.logOut:
        _logOut(context, ref);
    }
  }

  void _logOut(BuildContext context, WidgetRef ref) {
    ref.read(authControllerProvider.notifier).signOut();
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (Route<dynamic> route) => false,
    );
  }
}
