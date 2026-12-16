import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Promo code row with its apply button.
class PromoField extends StatelessWidget {
  const PromoField({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.confirmation_number_outlined,
            size: 22,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              AppStrings.promoHint,
              style: AppTypography.body.copyWith(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: AppRadii.pillRadius,
              border: Border.all(color: AppColors.primary, width: 1.4),
            ),
            alignment: Alignment.center,
            child: Text(
              AppStrings.promoApply,
              style: AppTypography.captionStrong.copyWith(
                fontSize: 15,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
