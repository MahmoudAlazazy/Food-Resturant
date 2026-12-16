import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Outlined pill button used for the secondary action.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.height = AppSizes.primaryButtonHeight,
    this.labelColor = AppColors.textPrimary,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final double height;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final IconData? leadingIcon = icon;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadii.pillRadius,
          border: Border.all(color: AppColors.divider),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (leadingIcon != null) ...<Widget>[
              Icon(leadingIcon, size: 18, color: labelColor),
              const SizedBox(width: AppSpacing.sm),
            ],
            Text(
              label,
              style: AppTypography.button.copyWith(color: labelColor),
            ),
          ],
        ),
      ),
    );
  }
}
