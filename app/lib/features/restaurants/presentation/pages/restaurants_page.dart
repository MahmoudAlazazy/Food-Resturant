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
import '../widgets/restaurant_list_loading_row.dart';
import '../widgets/restaurant_list_tile.dart';

/// Restaurants list with the three filter pills, optionally only one cuisine.
class RestaurantsPage extends ConsumerStatefulWidget {
  const RestaurantsPage({this.cuisine, super.key});

  /// The merchant cuisine this list is filtered to, when opened from a
  /// category.
  final String? cuisine;

  @override
  ConsumerState<RestaurantsPage> createState() => _RestaurantsPageState();
}

class _RestaurantsPageState extends ConsumerState<RestaurantsPage> {

  static const Map<RestaurantFilter, String> _filterLabels =
      <RestaurantFilter, String>{
    RestaurantFilter.all: AppStrings.filterAll,
    RestaurantFilter.topRated: AppStrings.filterTopRated,
    RestaurantFilter.offers: AppStrings.filterOffers,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(restaurantsCuisineProvider.notifier)
          .select(widget.cuisine ?? '');
    });
  }

  @override
  Widget build(BuildContext context) {
    final RestaurantFilter selected = ref.watch(restaurantFilterProvider);
    final String cuisine = ref.watch(restaurantsCuisineProvider);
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
                  Expanded(
                    child: Text(
                      cuisine.isEmpty ? AppStrings.restaurants : cuisine,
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
              child: AsyncView<RestaurantsState>(
                value: ref.watch(restaurantsProvider),
                onRetry: () => ref.invalidate(restaurantsProvider),
                builder: (RestaurantsState state) => ListView.builder(
                  padding: AppSpacing.screen,
                  itemCount: state.items.length + (state.hasMore ? 1 : 0),
                  itemBuilder: (BuildContext context, int index) {
                    if (index >= state.items.length) {
                      // The loading row at the end is what asks for the next
                      // page, so the list never shows a spinner over the top.
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        ref.read(restaurantsProvider.notifier).loadMore();
                      });
                      return const RestaurantListLoadingRow();
                    }
                    final Restaurant restaurant = state.items[index];
                    return RestaurantListTile(
                      restaurant: restaurant,
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.restaurant,
                        arguments: restaurant.id,
                      ),
                    );
                  },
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
