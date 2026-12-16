import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/rating_label.dart';
import '../../../catalog/domain/entities/restaurant_detail.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';
import '../widgets/menu_item_row.dart';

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
            _Hero(image: detail.restaurant.image),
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
                  _Tabs(
                    labels: _tabs,
                    selectedIndex: _tabIndex,
                    onChanged: (int index) =>
                        setState(() => _tabIndex = index),
                  ),
                  const SizedBox(height: 16),
                  for (final MenuItem item in detail.menu)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: MenuItemRow(item: item, onAdd: () {}),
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

class _Hero extends StatelessWidget {
  const _Hero({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 329,
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: AppImage(asset: image)),
          Positioned(
            top: 44,
            left: AppSpacing.screenHorizontal,
            right: AppSpacing.screenHorizontal,
            child: Row(
              children: <Widget>[
                AppBackButton(
                  onTap: () => Navigator.of(context).pop(),
                  background: AppColors.overlay,
                ),
                const Spacer(),
                CircleIconButton(
                  icon: Icons.favorite_border,
                  size: 40,
                  background: AppColors.overlay,
                  onTap: () {},
                ),
                const SizedBox(width: AppSpacing.sm),
                CircleIconButton(
                  icon: Icons.share_outlined,
                  size: 40,
                  background: AppColors.overlay,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: <Widget>[
          for (int index = 0; index < labels.length; index++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(index),
                child: Container(
                  padding: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: index == selectedIndex
                            ? AppColors.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    labels[index],
                    textAlign: TextAlign.center,
                    style: AppTypography.listTitle.copyWith(
                      color: index == selectedIndex
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
