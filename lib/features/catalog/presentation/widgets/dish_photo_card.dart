import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/discount_badge.dart';
import '../../../../core/widgets/rating_label.dart';
import '../../domain/entities/dish.dart';

/// Photo card of a dish: photo, discount badge, favourite toggle, name and rating.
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
      child: SizedBox(
        height: 148,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            AppImage(asset: dish.image, borderRadius: AppRadii.card),
            const DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadii.card,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: <double>[0.45, 1],
                  colors: <Color>[Color(0x00000000), Color(0xCC101113)],
                ),
              ),
            ),
            if (discount != null)
              Positioned(
                top: 10,
                left: 10,
                child: DiscountBadge(label: discount, compact: true),
              ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onFavoriteTap,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: Color(0x66000000),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 9,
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
                  const SizedBox(width: 6),
                  RatingLabel(
                    rating: dish.rating,
                    textStyle: AppTypography.captionStrong,
                    iconSize: 12,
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
