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
import '../../../catalog/domain/entities/explore_feed.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../widgets/explore_item_card.dart';

/// Explore tab: combos, specials and restaurant rows.
class ExplorePage extends ConsumerWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              Padding(
                padding: AppSpacing.screen,
                child: Row(
                  children: <Widget>[
                    const AppLogo(),
                    const Spacer(),
                    CircleIconButton(
                      icon: Icons.notifications_none,
                      size: 40,
                      showBadge: true,
                      onTap: () {},
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    CircleIconButton(
                      icon: Icons.favorite_border,
                      size: 40,
                      onTap: () {},
                    ),
                  ],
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
                      AppStrings.placeAudin,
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
                          AppRoutes.restaurants,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    CircleIconButton(
                      icon: Icons.tune,
                      size: AppSizes.searchFieldHeight,
                      iconSize: 20,
                      background: AppColors.primary,
                      iconColor: AppColors.black,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.restaurants,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _ExploreSection(
                title: AppStrings.combos,
                items: feed.combos,
                imageHeight: 76,
              ),
              const SizedBox(height: 18),
              _ExploreSection(
                title: AppStrings.specials,
                items: feed.specials,
                imageHeight: 76,
              ),
              const SizedBox(height: 18),
              _ExploreSection(
                title: AppStrings.nearbyRestaurants,
                items: feed.nearbyRestaurants,
                imageHeight: 60,
              ),
              const SizedBox(height: 18),
              _ExploreSection(
                title: AppStrings.popularRestaurants,
                items: feed.popularRestaurants,
                imageHeight: 60,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExploreSection extends StatelessWidget {
  const _ExploreSection({
    required this.title,
    required this.items,
    required this.imageHeight,
  });

  final String title;
  final List<ExploreItem> items;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: AppSpacing.screen,
          child: SectionHeader(
            title: title,
            onSeeAll: () =>
                Navigator.of(context).pushNamed(AppRoutes.restaurants),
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
              onTap: () {
                final ExploreItem item = items[index];
                if (item is ExploreRestaurant) {
                  Navigator.of(context).pushNamed(
                    AppRoutes.restaurant,
                    arguments: item.id,
                  );
                } else {
                  Navigator.of(context).pushNamed(AppRoutes.restaurants);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
