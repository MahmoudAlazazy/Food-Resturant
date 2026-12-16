import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/entities/dish_size.dart';
import '../formatting/price_formatter.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// One of the three portion tiles on the product screen.
class SizeTile extends StatelessWidget {
  const SizeTile({
    required this.size,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final DishSize size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color titleColor =
        selected ? AppColors.black : AppColors.textSecondary;
    final Color priceColor = selected ? AppColors.black : AppColors.textPrimary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: AppRadii.tile,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              size.label,
              style: AppTypography.caption.copyWith(color: titleColor),
            ),
            const SizedBox(height: 2),
            Text(
              formatEgp(size.finalPriceEgp),
              style: AppTypography.price.copyWith(color: priceColor),
            ),
          ],
        ),
      ),
    );
  }
}
