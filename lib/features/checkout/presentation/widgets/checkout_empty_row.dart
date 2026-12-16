import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Says what is missing and offers the one action that fixes it.
class CheckoutEmptyRow extends StatelessWidget {
  const CheckoutEmptyRow({
    required this.message,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(message, style: AppTypography.caption)),
        const SizedBox(width: AppSpacing.sm),
        TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel,
            style: AppTypography.bodyStrong.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
