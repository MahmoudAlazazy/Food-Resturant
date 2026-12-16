import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'auth_inline_link.dart';

/// "Already have an account? Login" style line at the bottom of a form.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    required this.question,
    required this.action,
    required this.onTap,
    super.key,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          question,
          style: AppTypography.body.copyWith(
            fontSize: 14,
            color: AppColors.textPrimary,
          ),
        ),
        AuthInlineLink(label: action, onTap: onTap),
      ],
    );
  }
}
