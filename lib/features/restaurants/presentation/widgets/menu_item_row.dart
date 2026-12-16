import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../catalog/domain/entities/restaurant_detail.dart';

/// One dish of the restaurant menu with its add button.
class MenuItemRow extends StatelessWidget {
  const MenuItemRow({
    required this.item,
    required this.onAdd,
    super.key,
  });

  final MenuItem item;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final String price = item.priceStartsFrom
        ? '${AppStrings.from} ${formatEgp(item.priceEgp)}'
        : formatEgp(item.priceEgp);
    return Row(
      children: <Widget>[
        SizedBox(
          width: 105,
          height: 76,
          child: AppImage(
            asset: item.image,
            borderRadius: AppRadii.smRadius,
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.name,
                style: AppTypography.cardTitle.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(price, style: AppTypography.caption.copyWith(fontSize: 13)),
            ],
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onAdd,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.add, size: 20, color: AppColors.black),
          ),
        ),
      ],
    );
  }
}
