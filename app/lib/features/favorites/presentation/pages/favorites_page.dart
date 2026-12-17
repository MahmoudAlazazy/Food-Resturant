import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/filter_pill.dart';
import '../../domain/entities/favorite_filter.dart';
import '../../domain/entities/favorite_item.dart';
import '../state/favorites_providers.dart';
import '../widgets/favorite_row.dart';

/// Favorites tab: saved restaurants, orders and dishes with their filters.
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<FavoriteItem> items = ref.watch(visibleFavoritesProvider);
    final Map<FavoriteFilter, int> counts = ref.watch(favoriteCountsProvider);
    final FavoriteFilter selected = ref.watch(favoritesFilterProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                0,
              ),
              child: Row(
                children: <Widget>[
                  CircleIconButton(
                    icon: Icons.arrow_back_ios_new,
                    iconSize: 16,
                    size: 44,
                    background: AppColors.surfaceMuted,
                    onTap: onBack,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        AppStrings.favoritesTitle,
                        style: AppTypography.screenTitle.copyWith(
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: AppSpacing.screen,
                itemCount: FavoriteFilter.values.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int index) {
                  final FavoriteFilter filter = FavoriteFilter.values[index];
                  return FilterPill(
                    label: '${filter.label} (${counts[filter] ?? 0})',
                    selected: filter == selected,
                    height: 34,
                    horizontalPadding: AppSpacing.md,
                    textStyle: AppTypography.captionStrong.copyWith(
                      fontSize: 13.5,
                    ),
                    onTap: () =>
                        ref.read(favoritesFilterProvider.notifier).select(filter),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: items.isEmpty
                  ? const _NoFavorites()
                  : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  0,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                itemCount: items.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (BuildContext context, int index) {
                  final FavoriteItem item = items[index];
                  return FavoriteRow(
                    item: item,
                    onTap: () => _open(context, ref, item),
                    onFavoriteTap: () =>
                        ref.read(favoritesProvider.notifier).toggle(item.id),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, WidgetRef ref, FavoriteItem item) {
    switch (item.kind) {
      case FavoriteKind.restaurant:
        Navigator.of(context).pushNamed(
          AppRoutes.restaurant,
          arguments: item.id,
        );
      case FavoriteKind.dish:
        final String? dishId = item.dishId;
        if (dishId != null) {
          Navigator.of(context).pushNamed(
            AppRoutes.product,
            arguments: dishId,
          );
        }
    }
  }
}

/// Nothing saved under this filter: say so instead of an empty page.
class _NoFavorites extends StatelessWidget {
  const _NoFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.favorite_border,
              size: 34,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.favoritesEmpty,
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
          ],
        ),
      ),
    );
  }
}
