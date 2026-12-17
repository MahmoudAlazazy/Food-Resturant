import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/search_field.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../catalog/domain/entities/dishes_scope.dart';
import '../../../catalog/domain/entities/explore_feed.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../state/explore_filters.dart';
import '../widgets/explore_filter_sheet.dart';
import '../widgets/explore_item_card.dart';

/// Explore tab: combos, specials and restaurant rows.
class ExplorePage extends ConsumerWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int? maxDelivery = ref.watch(exploreMaxDeliveryProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: AsyncView<ExploreFeed>(
          value: ref.watch(exploreFeedProvider),
          onRetry: () => ref.invalidate(exploreFeedProvider),
          builder: (ExploreFeed feed) => ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 20),
            children: <Widget>[
              const Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: <Widget>[AppLogo(), Spacer()],
                ),
              ),
              const SizedBox(height: 18),
              const Padding(
                padding: AppSpacing.screen,
                child: Text(
                  AppStrings.exploreFood,
                  style: AppTypography.screenTitle,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppStrings.placeTahrir,
                      style: AppTypography.listTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: SearchField(
                        hint: AppStrings.searchFoodRestaurant,
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.search,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    CircleIconButton(
                      icon: Icons.tune,
                      size: AppSizes.searchFieldHeight,
                      iconSize: 20,
                      background: maxDelivery == null
                          ? AppColors.primary
                          : AppColors.black,
                      iconColor: maxDelivery == null
                          ? AppColors.black
                          : AppColors.primary,
                      onTap: () => showExploreFilters(context, ref),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _ExploreSection(
                title: AppStrings.combos,
                items: feed.combos,
                imageHeight: 76,
                seeAll: const DishesScope(title: AppStrings.combos),
              ),
              const SizedBox(height: 18),
              _ExploreSection(
                title: AppStrings.specials,
                items: feed.specials,
                imageHeight: 76,
                seeAll: const DishesScope(title: AppStrings.specials),
              ),
              const SizedBox(height: 18),
              _ExploreSection(
                title: AppStrings.nearbyRestaurants,
                items: _within(feed.nearbyRestaurants, maxDelivery),
                imageHeight: 60,
              ),
              const SizedBox(height: 18),
              _ExploreSection(
                title: AppStrings.popularRestaurants,
                items: _within(feed.popularRestaurants, maxDelivery),
                imageHeight: 60,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The rows that arrive inside the chosen delivery window. Dishes have no
/// delivery window of their own, so a dish row is never narrowed.
List<ExploreItem> _within(List<ExploreItem> items, int? maxMinutes) {
  if (maxMinutes == null) return items;
  return items
      .where(
        (ExploreItem item) =>
            item is! ExploreRestaurant || item.deliveryMin <= maxMinutes,
      )
      .toList();
}

/// A dish opens its product page; a restaurant opens its own page.
void _openItem(BuildContext context, ExploreItem item) {
  switch (item) {
    case ExploreDish():
      Navigator.of(context).pushNamed(AppRoutes.product, arguments: item.id);
    case ExploreRestaurant():
      Navigator.of(context).pushNamed(AppRoutes.restaurant, arguments: item.id);
  }
}

class _ExploreSection extends StatelessWidget {
  const _ExploreSection({
    required this.title,
    required this.items,
    required this.imageHeight,
    this.seeAll,
  });

  final String title;
  final List<ExploreItem> items;
  final double imageHeight;

  /// The dish list this section opens; restaurant rows open the merchants list.
  final DishesScope? seeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: AppSpacing.screen,
          child: SectionHeader(
            title: title,
            onSeeAll: () {
              final DishesScope? scope = seeAll;
              if (scope == null) {
                Navigator.of(context).pushNamed(AppRoutes.restaurants);
                return;
              }
              Navigator.of(context).pushNamed(
                AppRoutes.dishes,
                arguments: scope,
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: imageHeight + 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            itemCount: items.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: AppSpacing.sm),
            itemBuilder: (BuildContext context, int index) => ExploreItemCard(
              item: items[index],
              imageHeight: imageHeight,
              onTap: () => _openItem(context, items[index]),
            ),
          ),
        ),
      ],
    );
  }
}
