import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/filter_pill.dart';
import '../../../catalog/domain/entities/restaurant.dart';
import '../../../catalog/domain/entities/restaurant_filter.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../widgets/restaurant_list_tile.dart';

/// Restaurants list with the three filter pills.
class RestaurantsPage extends ConsumerWidget {
  const RestaurantsPage({super.key});

  static const Map<RestaurantFilter, String> _filterLabels =
      <RestaurantFilter, String>{
    RestaurantFilter.all: AppStrings.filterAll,
    RestaurantFilter.topRated: AppStrings.filterTopRated,
    RestaurantFilter.offers: AppStrings.filterOffers,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RestaurantFilter selected = ref.watch(restaurantFilterProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: <Widget>[
                  AppBackButton(onTap: () => Navigator.of(context).pop()),
                  const Expanded(
                    child: Text(
                      AppStrings.restaurants,
                      textAlign: TextAlign.center,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                  const SizedBox(
                    width: 40,
                    child: Icon(
                      Icons.tune,
                      size: 22,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: AppSpacing.screen,
                children: <Widget>[
                  for (final RestaurantFilter filter
                      in RestaurantFilter.values) ...<Widget>[
                    if (filter != RestaurantFilter.values.first)
                      const SizedBox(width: AppSpacing.sm),
                    FilterPill(
                      label: _filterLabels[filter] ?? '',
                      selected: filter == selected,
                      onTap: () => ref
                          .read(restaurantFilterProvider.notifier)
                          .select(filter),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AsyncView<List<Restaurant>>(
                value: ref.watch(restaurantsProvider),
                onRetry: () => ref.invalidate(restaurantsProvider),
                builder: (List<Restaurant> restaurants) => ListView.builder(
                  padding: AppSpacing.screen,
                  itemCount: restaurants.length,
                  itemBuilder: (BuildContext context, int index) =>
                      RestaurantListTile(
                    restaurant: restaurants[index],
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.restaurant,
                      arguments: restaurants[index].id,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(
        currentIndex: 0,
        onTap: _noop,
      ),
    );
  }

  static void _noop(int index) {}
}
