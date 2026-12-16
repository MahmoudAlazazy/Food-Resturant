import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../widgets/auth_submit_button.dart';

/// What the success screen shows and where its button goes.
class AuthSuccessArgs {
  const AuthSuccessArgs({
    required this.title,
    required this.body,
    required this.ctaLabel,
    required this.destination,
  });

  final String title;
  final String body;
  final String ctaLabel;
  final String destination;
}

/// Confirmation used at the end of registration and of the password reset.
class AuthSuccessPage extends StatelessWidget {
  const AuthSuccessPage({required this.args, super.key});

  final AuthSuccessArgs args;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            children: <Widget>[
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.14),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 46,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                args.title,
                textAlign: TextAlign.center,
                style: AppTypography.display,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                args.body,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(height: 1.5),
              ),
              const Spacer(),
              AuthSubmitButton(
                label: args.ctaLabel,
                onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  args.destination,
                  (Route<dynamic> route) => false,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
