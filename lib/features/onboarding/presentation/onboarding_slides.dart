import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_strings.dart';

/// One page of the intro carousel.
class OnboardingSlideData {
  const OnboardingSlideData({
    required this.background,
    required this.cards,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.showsSignIn,
  });

  final String background;
  final List<String> cards;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final bool showsSignIn;
}

/// The three intro pages: two new ones and the reference "Dinner at your door".
const List<OnboardingSlideData> onboardingSlides = <OnboardingSlideData>[
  OnboardingSlideData(
    background: AppAssets.restaurantHero,
    cards: <String>[
      AppAssets.comboBurger,
      AppAssets.comboPizza,
      AppAssets.comboGrill,
    ],
    title: AppStrings.onboardingDiscoverTitle,
    subtitle: AppStrings.onboardingDiscoverSubtitle,
    ctaLabel: AppStrings.onboardingNext,
    showsSignIn: false,
  ),
  OnboardingSlideData(
    background: AppAssets.orderDeliveredBackground,
    cards: <String>[
      AppAssets.specialSteak,
      AppAssets.specialPasta,
      AppAssets.specialSalmon,
    ],
    title: AppStrings.onboardingTrackTitle,
    subtitle: AppStrings.onboardingTrackSubtitle,
    ctaLabel: AppStrings.onboardingNext,
    showsSignIn: false,
  ),
  OnboardingSlideData(
    background: AppAssets.onboardingBackground,
    cards: <String>[
      AppAssets.onboardingDishOne,
      AppAssets.onboardingDishTwo,
      AppAssets.onboardingDishThree,
    ],
    title: AppStrings.onboardingTitle,
    subtitle: AppStrings.onboardingSubtitle,
    ctaLabel: AppStrings.onboardingCta,
    showsSignIn: true,
  ),
];
