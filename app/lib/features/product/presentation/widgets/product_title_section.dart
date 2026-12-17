import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/discount_badge.dart';
import '../../../../core/widgets/rating_label.dart';
import '../../../catalog/domain/entities/product_detail.dart';
import '../../../favorites/presentation/state/favorites_providers.dart';

/// The discount badge and the rating, then the dish name and its save control.
class ProductTitleSection extends StatelessWidget {
  const ProductTitleSection({required this.detail, super.key});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _BadgeRow(detail: detail),
        const SizedBox(height: AppSpacing.md),
        _TitleRow(detail: detail),
      ],
    );
  }
}

class _BadgeRow extends StatelessWidget {
  const _BadgeRow({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context) {
    final String? discount = detail.dish.discountLabel;
    // A dish nobody has reviewed yet shows no stars at all: "0.0 (0)" reads as
    // a zero-star dish rather than a new one, and every dish a merchant imports
    // starts exactly there.
    final double shown = detail.dish.shownRating;
    final bool hasRating = shown > 0 || (detail.dish.reviewCount ?? 0) > 0;
    return Row(
      children: <Widget>[
        if (discount != null) DiscountBadge(label: discount),
        const Spacer(),
        if (hasRating)
          RatingLabel(
            rating: shown,
            reviewCount: detail.dish.reviewCount,
            textStyle: AppTypography.caption.copyWith(fontSize: 13),
            iconSize: 16,
          ),
      ],
    );
  }
}

class _TitleRow extends ConsumerWidget {
  const _TitleRow({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool saved =
        ref.watch(favoriteDishIdsProvider).contains(detail.dish.id);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            detail.dish.name,
            style: AppTypography.display.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ref.read(favoritesProvider.notifier).toggleDish(
                dishId: detail.dish.id,
                name: detail.dish.name,
                image: detail.dish.image,
                rating: detail.dish.shownRating,
                reviewCount: detail.dish.reviewCount ?? 0,
                priceLabel: detail.restaurantName,
              ),
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(7)),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Icon(
              saved ? Icons.bookmark : Icons.bookmark_border,
              size: 15,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
