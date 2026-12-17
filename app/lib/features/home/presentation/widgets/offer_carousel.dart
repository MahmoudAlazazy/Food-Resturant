import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../catalog/domain/entities/offer.dart';

/// Exclusive offers banner: it moves to the next offer on its own, and stops
/// moving while the shopper is swiping or right after they do.
class OfferCarousel extends StatefulWidget {
  const OfferCarousel({
    required this.offers,
    required this.onOrderNow,
    super.key,
  });

  final List<Offer> offers;
  final ValueChanged<Offer> onOrderNow;

  @override
  State<OfferCarousel> createState() => _OfferCarouselState();
}

class _OfferCarouselState extends State<OfferCarousel> {
  static const Duration _dwell = Duration(seconds: 4);
  static const Duration _pauseAfterTouch = Duration(seconds: 6);

  final PageController _controller = PageController();
  Timer? _timer;
  int _index = 0;
  bool _touching = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    if (widget.offers.length < 2) {
      return;
    }
    _timer = Timer.periodic(_dwell, (_) {
      if (_touching || !mounted || !_controller.hasClients) {
        return;
      }
      final int next = (_index + 1) % widget.offers.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
      );
    });
  }

  void _onTouchStart(PointerDownEvent event) {
    _touching = true;
    _timer?.cancel();
  }

  void _onTouchEnd(PointerUpEvent event) {
    _touching = false;
    _timer?.cancel();
    _timer = Timer(_pauseAfterTouch, _start);
  }

  @override
  Widget build(BuildContext context) {
    // The banner keeps the reference height on a phone and gives height back on
    // a short window, so it and the nav bar never meet.
    final bool compact = MediaQuery.sizeOf(context).height < 560;
    final double bannerHeight = compact ? 142 : 173;
    return Column(
      children: <Widget>[
        Padding(
          padding: AppSpacing.screen,
          child: SizedBox(
            height: bannerHeight,
            child: Listener(
              onPointerDown: _onTouchStart,
              onPointerUp: _onTouchEnd,
              onPointerCancel: (PointerCancelEvent event) => _onTouchEnd(
                PointerUpEvent(position: event.position),
              ),
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.offers.length,
                onPageChanged: (int index) => setState(() => _index = index),
                itemBuilder: (BuildContext context, int index) => _OfferBanner(
                  offer: widget.offers[index],
                  height: bannerHeight,
                  compact: compact,
                  onTap: () => widget.onOrderNow(widget.offers[index]),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        OfferDots(activeIndex: _index, count: widget.offers.length),
      ],
    );
  }
}

/// One offer: green panel on the left, photo on the right.
class _OfferBanner extends StatelessWidget {
  const _OfferBanner({
    required this.offer,
    required this.height,
    required this.compact,
    required this.onTap,
  });

  final Offer offer;
  final double height;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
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
              padding: EdgeInsets.fromLTRB(20, compact ? 13 : 18, 0,
                  compact ? 13 : 18),
              child: FractionallySizedBox(
                widthFactor: 0.56,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      offer.title,
                      style: AppTypography.display.copyWith(
                        fontSize: compact ? 26 : 30,
                        height: 1.02,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: compact ? 5 : 8),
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
                        height: compact ? 34 : 40,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: const BoxDecoration(
                          color: AppColors.background,
                          borderRadius: AppRadii.pillRadius,
                        ),
                        // The pill hugs its label as it always did; the label
                        // sits centred inside it.
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            offer.ctaLabel,
                            textAlign: TextAlign.center,
                            style: AppTypography.captionStrong,
                          ),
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
    );
  }
}

/// The page dots shown under the carousel.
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
