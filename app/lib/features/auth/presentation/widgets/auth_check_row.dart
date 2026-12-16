import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Green tick plus a label, with an optional trailing action.
class AuthCheckRow extends StatelessWidget {
  const AuthCheckRow({
    required this.label,
    this.trailing,
    this.checked = true,
    this.onToggle,
    super.key,
  });

  final Widget label;
  final Widget? trailing;
  final bool checked;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final Widget? action = trailing;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onToggle,
          child: Icon(
            checked ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 22,
            color: checked ? AppColors.primary : AppColors.textTertiary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: label),
        if (action != null) ...<Widget>[
          const SizedBox(width: AppSpacing.sm),
          action,
        ],
      ],
    );
  }
}
