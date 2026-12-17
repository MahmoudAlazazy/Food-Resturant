import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/rating_label.dart';
import '../../../catalog/domain/entities/restaurant_detail.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../widgets/menu_item_row.dart';
import '../widgets/restaurant_hero.dart';
import '../widgets/restaurant_info_tab.dart';
import '../widgets/restaurant_reviews_tab.dart';
import '../widgets/restaurant_tabs.dart';

/// Restaurant screen: hero, header, tabs and the menu list.
class RestaurantDetailPage extends ConsumerStatefulWidget {
  const RestaurantDetailPage({required this.restaurantId, super.key});

  final String restaurantId;

  @override
  ConsumerState<RestaurantDetailPage> createState() =>
      _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends ConsumerState<RestaurantDetailPage> {
  int _tabIndex = 0;

  static const List<String> _tabs = <String>[
    AppStrings.menuTab,
    AppStrings.reviewsTab,
    AppStrings.infoTab,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AsyncView<RestaurantDetail>(
        value: ref.watch(restaurantDetailProvider(widget.restaurantId)),
        onRetry: () =>
            ref.invalidate(restaurantDetailProvider(widget.restaurantId)),
        builder: (RestaurantDetail detail) => ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            RestaurantHero(image: detail.restaurant.image),
            Padding(
              padding: AppSpacing.screen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          detail.restaurant.name,
                          style: AppTypography.screenTitle.copyWith(
                            fontSize: 26,
                          ),
                        ),
                      ),
                      RatingLabel(
                        rating: detail.restaurant.rating,
                        reviewCount: detail.restaurant.reviewCount,
                        textStyle: AppTypography.caption.copyWith(fontSize: 13),
                        iconSize: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.location_on,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(detail.address, style: AppTypography.caption),
                      const SizedBox(width: 10),
                      Container(
                        width: 1,
                        height: 14,
                        color: AppColors.divider,
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.access_time,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${detail.restaurant.deliveryMin}\u2013'
                        '${detail.restaurant.deliveryMax} min',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  RestaurantTabs(
                    labels: _tabs,
                    selectedIndex: _tabIndex,
                    onChanged: (int index) =>
                        setState(() => _tabIndex = index),
                  ),
                  const SizedBox(height: 16),
                  if (_tabIndex == 0)
                    for (final MenuItem item in detail.menu)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: MenuItemRow(
                          item: item,
                          onAdd: () => Navigator.of(context).pushNamed(
                            AppRoutes.product,
                            arguments: item.id,
                          ),
                        ),
                      ),
                  if (_tabIndex == 1)
                    RestaurantReviewsTab(restaurantId: widget.restaurantId),
                  if (_tabIndex == 2)
                    RestaurantInfoTab(
                      restaurant: detail.restaurant,
                      address: detail.address,
                    ),
                ],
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
