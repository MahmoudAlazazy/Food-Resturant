import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';

/// Confirmation screen shown after an order is placed.
class OrderDeliveredPage extends StatelessWidget {
  const OrderDeliveredPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const AppImage(asset: AppAssets.orderDeliveredBackground),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: <double>[0, 0.22, 0.62, 1],
                colors: <Color>[
                  Color(0xCC101113),
                  Color(0x33101113),
                  Color(0x00101113),
                  Color(0xE6101113),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                  child: Row(
                    children: <Widget>[
                      AppBackButton(
                        onTap: () => Navigator.of(context).pop(),
                        background: AppColors.surface.withValues(alpha: 0.7),
                      ),
                      const Expanded(
                        child: Center(child: AppLogo()),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                const _DeliveredBadge(),
                const SizedBox(height: 22),
                Text(
                  AppStrings.orderDeliveredTitle,
                  style: AppTypography.display.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppStrings.orderDeliveredBody,
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(height: 1.5),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 0, 26, 24),
                  child: Column(
                    children: <Widget>[
                      PrimaryButton(
                        label: AppStrings.viewReceipt,
                        icon: Icons.receipt_long,
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.orders,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SecondaryButton(
                        label: AppStrings.rateOrder,
                        icon: Icons.star_border,
                        onTap: () {},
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

class _DeliveredBadge extends StatelessWidget {
  const _DeliveredBadge();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const _SparkLines(),
        const SizedBox(width: 14),
        Container(
          width: 62,
          height: 62,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 34, color: AppColors.black),
        ),
        const SizedBox(width: 14),
        const _SparkLines(),
      ],
    );
  }
}

class _SparkLines extends StatelessWidget {
  const _SparkLines();

  @override
  Widget build(BuildContext context) {
    const List<double> lengths = <double>[26, 34, 20];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final double length in lengths)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.5),
            child: Container(
              width: length,
              height: 2,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.all(Radius.circular(2)),
              ),
            ),
          ),
      ],
    );
  }
}
