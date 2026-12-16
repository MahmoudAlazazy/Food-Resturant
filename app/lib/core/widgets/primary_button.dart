import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Solid green pill button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.height = AppSizes.primaryButtonHeight,
    this.trailingLabel,
    this.labelColor = AppColors.black,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final double height;
  final String? trailingLabel;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final IconData? leadingIcon = icon;
    final String? trailing = trailingLabel;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: AppRadii.pillRadius,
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
            if (trailing != null) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              Text(
                trailing,
                style: AppTypography.button.copyWith(color: labelColor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
