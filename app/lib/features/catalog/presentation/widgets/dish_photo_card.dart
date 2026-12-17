import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/discount_badge.dart';
import '../../../../core/widgets/rating_label.dart';
import '../../domain/entities/dish.dart';

/// Photo card of a dish: the photo with its badge and favourite toggle, and a
/// dark footer under it holding the name and the rating.
class DishPhotoCard extends StatelessWidget {
  const DishPhotoCard({
    required this.dish,
    required this.onTap,
    required this.onFavoriteTap,
    this.isFavorite = false,
    super.key,
  });

  final Dish dish;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final String? discount = dish.discountLabel;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadii.md),
                topRight: Radius.circular(AppRadii.md),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  AppImage(asset: dish.image),
                  if (discount != null)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: DiscountBadge(label: discount, compact: true),
                    ),
                  Positioned(
                    top: 9,
                    right: 9,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onFavoriteTap,
                      child: Container(
                        width: 31,
                        height: 31,
                        decoration: const BoxDecoration(
                          color: Color(0x8C000000),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(AppRadii.md),
                bottomRight: Radius.circular(AppRadii.md),
              ),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    dish.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle.copyWith(fontSize: 14),
                  ),
                ),
                if (dish.shownRating > 0) ...<Widget>[
                  const SizedBox(width: 6),
                  RatingLabel(
                    rating: dish.shownRating,
                    showParens: false,
                    textStyle: AppTypography.captionStrong,
                    iconSize: 14,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
