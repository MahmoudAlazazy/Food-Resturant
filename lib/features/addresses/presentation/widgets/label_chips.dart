import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/address.dart';

/// Home / Work / Other, the three labels the add address form offers.
class LabelChips extends StatelessWidget {
  const LabelChips({required this.selected, required this.onChanged, super.key});

  final AddressLabel selected;
  final ValueChanged<AddressLabel> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final AddressLabel label in AddressLabel.values)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(label),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: label == selected
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : AppColors.surface,
                  borderRadius: AppRadii.pillRadius,
                  border: Border.all(
                    color: label == selected
                        ? AppColors.primary
                        : Colors.transparent,
                  ),
                ),
                child: Text(
                  label.api,
                  style: AppTypography.listTitle.copyWith(
                    fontSize: 15,
                    color: label == selected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
