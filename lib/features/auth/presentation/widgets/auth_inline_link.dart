import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Green underlined text that behaves like a link.
class AuthInlineLink extends StatelessWidget {
  const AuthInlineLink({
    required this.label,
    required this.onTap,
    this.fontSize = 14,
    this.underline = true,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final double fontSize;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Text(
        label,
        style: AppTypography.authLink.copyWith(
          fontSize: fontSize,
          decoration: underline ? TextDecoration.underline : null,
          decorationColor: AppColors.primary,
        ),
      ),
    );
  }
}
