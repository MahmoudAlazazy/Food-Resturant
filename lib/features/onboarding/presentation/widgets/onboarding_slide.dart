import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../onboarding_slides.dart';
import 'onboarding_dish_card.dart';
import 'onboarding_dots.dart';

/// One intro page: full bleed photo, dish cards, copy and the green action.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    required this.data,
    required this.dotIndex,
    required this.dotCount,
    required this.onCta,
    this.onSkip,
    this.onSignIn,
    super.key,
  });

  final OnboardingSlideData data;
  final int dotIndex;
  final int dotCount;
  final VoidCallback onCta;
  final VoidCallback? onSkip;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? skip = onSkip;
    final VoidCallback? signIn = onSignIn;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          data.background,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
        ),
        const _BottomScrim(),
        _DishCardsRow(cards: data.cards),
        SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    if (skip != null) _SkipButton(onTap: skip),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 0, 26, 26),
                child: Column(
                  children: <Widget>[
                    Text(
                      data.title,
                      textAlign: TextAlign.center,
                      style: AppTypography.display,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      data.subtitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    OnboardingDots(count: dotCount, index: dotIndex),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(label: data.ctaLabel, onTap: onCta),
                    if (data.showsSignIn && signIn != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      _SignInRow(onTap: signIn),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DishCardsRow extends StatelessWidget {
  const _DishCardsRow({required this.cards});

  final List<String> cards;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 26,
            top: 430,
            width: 112,
            height: 126,
            child: OnboardingDishCard(asset: cards[0], angle: -0.12),
          ),
          Positioned(
            left: 148,
            top: 408,
            width: 122,
            height: 142,
            child: OnboardingDishCard(asset: cards[1], angle: 0.02),
          ),
          Positioned(
            left: 276,
            top: 430,
            width: 112,
            height: 126,
            child: OnboardingDishCard(asset: cards[2], angle: 0.12),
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
          stops: <double>[0.42, 0.76, 1],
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

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted.withValues(alpha: 0.85),
          borderRadius: AppRadii.pillRadius,
        ),
        child: const Text(
          AppStrings.onboardingSkip,
          style: AppTypography.listTitle,
        ),
      ),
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
