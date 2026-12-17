import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../catalog/domain/entities/home_feed.dart';
import '../../../catalog/domain/entities/offer.dart';
import '../../../catalog/presentation/state/catalog_providers.dart';

/// Every exclusive offer; each one opens the dish it promotes.
class OffersPage extends ConsumerWidget {
  const OffersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: <Widget>[
                  AppBackButton(onTap: () => Navigator.of(context).pop()),
                  const Expanded(
                    child: Text(
                      AppStrings.exclusiveOffers,
                      textAlign: TextAlign.center,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: AsyncView<HomeFeed>(
                value: ref.watch(homeFeedProvider),
                onRetry: () => ref.invalidate(homeFeedProvider),
                builder: (HomeFeed feed) => ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    0,
                    AppSpacing.screenHorizontal,
                    AppSpacing.xxl,
                  ),
                  itemCount: feed.offers.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (BuildContext context, int index) =>
                      _OfferCard(offer: feed.offers[index]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    final String? dishId = offer.dishId;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: dishId == null
          ? null
          : () => Navigator.of(context).pushNamed(
                AppRoutes.product,
                arguments: dishId,
              ),
      child: Container(
        height: 150,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(borderRadius: AppRadii.card),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            AppImage(asset: offer.image),
            // The photo can be bright anywhere, so the words sit on a scrim.
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 104,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0x00000000),
                      AppColors.overlay,
                      AppColors.overlay,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(offer.title, style: AppTypography.cardTitle),
                  const SizedBox(height: 4),
                  Text(
                    offer.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
