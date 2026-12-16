import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/delivery_label.dart';
import '../../../../core/widgets/rating_label.dart';
import '../../../catalog/domain/entities/restaurant.dart';

/// One row of the restaurants list.
class RestaurantListTile extends StatelessWidget {
  const RestaurantListTile({
    required this.restaurant,
    required this.onTap,
    super.key,
  });

  final Restaurant restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 108,
                  height: 94,
                  child: AppImage(
                    asset: restaurant.image,
                    borderRadius: AppRadii.tile,
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        restaurant.name,
                        style: AppTypography.cardTitle.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: 4),
                      Text(restaurant.cuisine, style: AppTypography.caption),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          RatingLabel(
                            rating: restaurant.rating,
                            reviewCount: restaurant.reviewCount,
                            textStyle: AppTypography.caption,
                            iconSize: 13,
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 1,
                            height: 14,
                            color: AppColors.divider,
                          ),
                          const SizedBox(width: 8),
                          DeliveryLabel(
                            minutes: restaurant.deliveryMin,
                            maxMinutes: restaurant.deliveryMax,
                            iconSize: 13,
                          ),
                          if (restaurant.deliveryFeeEgp > 0) ...<Widget>[
                            const SizedBox(width: 8),
                            Container(
                              width: 1,
                              height: 14,
                              color: AppColors.divider,
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.delivery_dining,
                              size: 13,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              formatEgp(restaurant.deliveryFeeEgp),
                              style: AppTypography.caption,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 22,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.divider, height: 1),
        ],
      ),
    );
  }
}
