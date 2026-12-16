import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/order.dart';

/// One past order: photo, number, status, total and the repeat action.
class OrderCard extends StatelessWidget {
  const OrderCard({
    required this.order,
    required this.onOrderAgain,
    this.onTap,
    super.key,
  });

  final Order order;
  final VoidCallback onOrderAgain;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadii.card,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: 140,
              height: 140,
              child: AppImage(
                asset: order.image,
                borderRadius: AppRadii.tile,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(order.restaurantName, style: AppTypography.cardTitle),
                  const SizedBox(height: 3),
                  Text('Order #${order.number}', style: AppTypography.caption),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      if (order.isDelivered)
                        const StatusPill(label: AppStrings.delivered),
                      const Spacer(),
                      Text(
                        formatDzd(order.totalDzd),
                        style: AppTypography.price,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _OrderAgainButton(onTap: onOrderAgain),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderAgainButton extends StatelessWidget {
  const _OrderAgainButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          borderRadius: AppRadii.pillRadius,
          border: Border.all(color: AppColors.primary),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.refresh, size: 15, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              AppStrings.orderAgain,
              style: AppTypography.captionStrong.copyWith(
                color: AppColors.primary,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
