import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/quantity_stepper.dart';

/// The bar under the product: quantity, the struck price when there is a
/// discount, and the add to cart pill.
class ProductAddBar extends StatelessWidget {
  const ProductAddBar({
    required this.price,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.onAdd,
    this.originalPrice,
    this.discountPercent = 0,
    super.key,
  });

  final int price;

  /// The price before the dish discount; only shown when there is one.
  final int? originalPrice;
  final int discountPercent;

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final int? before = originalPrice;
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            QuantityStepper(
              quantity: quantity,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (discountPercent > 0 && before != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 4),
                      child: Row(
                        children: <Widget>[
                          Text(
                            formatEgp(before * quantity),
                            style: AppTypography.caption.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$discountPercent% OFF',
                            style: AppTypography.captionStrong.copyWith(
                              fontSize: 11,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  PrimaryButton(
                    label: AppStrings.add,
                    trailingLabel: '\u00b7 ${formatEgp(price * quantity)}',
                    height: 48,
                    onTap: onAdd,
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
