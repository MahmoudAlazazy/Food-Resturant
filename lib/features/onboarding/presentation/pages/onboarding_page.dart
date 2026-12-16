import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/primary_button.dart';

/// First screen of the app: a full bleed photo with the entry points.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const AppImage(asset: AppAssets.onboardingBackground),
          const _BottomScrim(),
          SafeArea(
            child: Column(
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[_CityBadge()],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 0, 26, 30),
                  child: Column(
                    children: <Widget>[
                      const Text(
                        AppStrings.onboardingTitle,
                        textAlign: TextAlign.center,
                        style: AppTypography.display,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        AppStrings.onboardingSubtitle,
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(height: 1.5),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      PrimaryButton(
                        label: AppStrings.onboardingCta,
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.main,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SignInRow(
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.main),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomScrim extends StatelessWidget {
  const _BottomScrim();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: <double>[0.45, 0.78, 1],
          colors: <Color>[
            Color(0x00101113),
            Color(0xE6101113),
            AppColors.background,
          ],
        ),
      ),
    );
  }
}

class _CityBadge extends StatelessWidget {
  const _CityBadge();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted.withValues(alpha: 0.85),
            borderRadius: AppRadii.pillRadius,
          ),
          child: const Text(
            AppStrings.onboardingBadge,
            style: AppTypography.listTitle,
          ),
        ),
        const SizedBox(width: 10),
        const Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
      ],
    );
  }
}

class _SignInRow extends StatelessWidget {
  const _SignInRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            AppStrings.onboardingSignInQuestion,
            style: AppTypography.body.copyWith(color: AppColors.textPrimary),
          ),
          Text(
            AppStrings.onboardingSignIn,
            style: AppTypography.bodyStrong.copyWith(
              color: AppColors.primary,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
