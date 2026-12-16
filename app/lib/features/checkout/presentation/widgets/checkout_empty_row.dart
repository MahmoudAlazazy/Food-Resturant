import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Says what is missing and offers the one action that fixes it.
class CheckoutEmptyRow extends StatelessWidget {
  const CheckoutEmptyRow({
    required this.message,
    required this.actionLabel,
    required this.icon,
    required this.onAction,
    super.key,
  });

  final String message;
  final String actionLabel;
  final IconData icon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(message, style: AppTypography.caption)),
        const SizedBox(width: AppSpacing.sm),
        _EmptyRowAction(label: actionLabel, icon: icon, onTap: onAction),
      ],
    );
  }
}

/// Outlined pill action, the same shape as the other secondary actions.
class _EmptyRowAction extends StatelessWidget {
  const _EmptyRowAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          borderRadius: AppRadii.pillRadius,
          border: Border.all(color: AppColors.primary),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 15, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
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
