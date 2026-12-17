import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/rating_label.dart';
import '../../domain/entities/favorite_item.dart';

/// One saved item: photo, title, subtitle, rating, heart and chevron.
class FavoriteRow extends StatelessWidget {
  const FavoriteRow({
    required this.item,
    required this.onTap,
    required this.onFavoriteTap,
    super.key,
  });

  final FavoriteItem item;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadii.card,
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 84,
              height: 84,
              child: AppImage(asset: item.image, borderRadius: AppRadii.tile),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      fontSize: 13.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (RatingLabel.shows(item.rating, item.reviewCount)) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    RatingLabel(
                      rating: item.rating,
                      reviewCount: item.reviewCount,
                      iconSize: 15,
                      textStyle: AppTypography.captionStrong.copyWith(
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(
              height: 84,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onFavoriteTap,
                    child: Icon(
                      item.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 22,
                      color: item.isFavorite
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 22,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
