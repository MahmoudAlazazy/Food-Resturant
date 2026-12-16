import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../catalog/domain/entities/offer.dart';

/// Exclusive offers card: green panel on the left, photo on the right.
class OfferCarousel extends StatelessWidget {
  const OfferCarousel({
    required this.offers,
    required this.onOrderNow,
    super.key,
  });

  final List<Offer> offers;
  final ValueChanged<Offer> onOrderNow;

  @override
  Widget build(BuildContext context) {
    final Offer offer = offers.first;
    return Padding(
      padding: AppSpacing.screen,
      child: GestureDetector(
        onTap: () => onOrderNow(offer),
        child: Container(
          height: 173,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(borderRadius: AppRadii.card),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Align(
                alignment: Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.55,
                  heightFactor: 1,
                  child: AppImage(asset: offer.image),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    stops: <double>[0, 0.36, 0.62],
                    colors: <Color>[
                      AppColors.primaryDark,
                      Color(0xE60B7D44),
                      Color(0x000B7D44),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 0, 18),
                child: FractionallySizedBox(
                  widthFactor: 0.56,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        offer.title,
                        style: AppTypography.display.copyWith(
                          fontSize: 30,
                          height: 1.02,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        offer.subtitle,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                      const Spacer(),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: const BoxDecoration(
                            color: AppColors.background,
                            borderRadius: AppRadii.pillRadius,
                          ),
                          child: Text(
                            offer.ctaLabel,
                            style: AppTypography.captionStrong,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The five page dots shown under the carousel.
class OfferDots extends StatelessWidget {
  const OfferDots({this.activeIndex = 0, this.count = 5, super.key});

  final int activeIndex;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int index = 0; index < count; index++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: index == activeIndex
                    ? AppColors.primary
                    : AppColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
