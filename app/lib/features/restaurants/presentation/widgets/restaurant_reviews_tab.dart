import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/rating_label.dart';
import '../../../catalog/domain/entities/restaurant_reviews.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';

/// Reviews tab: the rating summary followed by the written reviews.
class RestaurantReviewsTab extends ConsumerWidget {
  const RestaurantReviewsTab({required this.restaurantId, super.key});

  final String restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView<RestaurantReviews>(
      value: ref.watch(restaurantReviewsProvider(restaurantId)),
      onRetry: () => ref.invalidate(restaurantReviewsProvider(restaurantId)),
      builder: (RestaurantReviews reviews) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                reviews.rating.toStringAsFixed(1),
                style: AppTypography.display.copyWith(fontSize: 34),
              ),
              const SizedBox(width: AppSpacing.md),
              RatingLabel(
                rating: reviews.rating,
                reviewCount: reviews.reviewCount,
                textStyle: AppTypography.caption.copyWith(fontSize: 13),
                iconSize: 16,
              ),
            ],
          ),
          if (reviews.items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxl),
              child: Text(
                'No written reviews yet',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          for (final RestaurantReview review in reviews.items)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: _ReviewTile(review: review),
            ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final RestaurantReview review;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  review.userName,
                  style: AppTypography.cardTitle.copyWith(fontSize: 15),
                ),
              ),
              RatingLabel(
                rating: review.rating.toDouble(),
                showParens: false,
              ),
            ],
          ),
          if (review.comment.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(review.comment, style: AppTypography.body),
          ],
        ],
      ),
    );
  }
}
