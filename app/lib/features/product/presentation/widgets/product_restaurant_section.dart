import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/cloche_icon.dart';
import '../../../catalog/domain/entities/product_detail.dart';
import 'product_info_tile.dart';

/// The kitchen that cooks the dish, then preparation time and cuisine.
class ProductRestaurantSection extends StatelessWidget {
  const ProductRestaurantSection({required this.detail, super.key});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.restaurant,
            arguments: detail.restaurantId,
          ),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 70,
                height: 50,
                child: AppImage(
                  asset: detail.restaurantImage,
                  borderRadius: AppRadii.smRadius,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(detail.restaurantName, style: AppTypography.cardTitle),
                    const SizedBox(height: AppSpacing.xxs),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.location_on,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Flexible(
                          child: Text(
                            detail.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption,
                          ),
                        ),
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
        const SizedBox(height: 14),
        const Divider(color: AppColors.divider, height: 1),
        const SizedBox(height: AppSpacing.lg),
        _InfoCard(detail: detail),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.tile,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: ProductInfoTile(
              icon: const Icon(Icons.access_time),
              label: AppStrings.preparationTime,
              value: '${detail.preparationMinutes} min',
            ),
          ),
          Container(width: 1, height: 34, color: AppColors.divider),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: ProductInfoTile(
              icon: const ClocheIcon(color: AppColors.textPrimary, size: 17),
              label: AppStrings.cuisine,
              value: detail.cuisine,
            ),
          ),
        ],
      ),
    );
  }
}
