import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../catalog/domain/entities/explore_feed.dart';

/// One item of an explore row: dish with a price, or restaurant with a
/// delivery window.
class ExploreItemCard extends StatelessWidget {
  const ExploreItemCard({
    required this.item,
    required this.imageHeight,
    required this.onTap,
    super.key,
  });

  final ExploreItem item;
  final double imageHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String subtitle = switch (item) {
      final ExploreDish dish => formatDzd(dish.priceDzd),
      final ExploreRestaurant restaurant =>
        formatDeliveryWindow(restaurant.deliveryMin, restaurant.deliveryMax),
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: imageHeight,
              width: double.infinity,
              child: AppImage(
                asset: item.image,
                borderRadius: AppRadii.tile,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.captionStrong.copyWith(fontSize: 12),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
