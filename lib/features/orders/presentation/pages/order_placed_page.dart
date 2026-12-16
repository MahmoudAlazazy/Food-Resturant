import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/orders_feed.dart';
import '../state/orders_providers.dart';

/// What the confirmation screen shows.
class OrderPlacedArgs {
  const OrderPlacedArgs({required this.number, required this.totalEgp});

  final String number;
  final int totalEgp;
}

/// Confirmation shown right after the order is placed.
class OrderPlacedPage extends ConsumerWidget {
  const OrderPlacedPage({required this.args, super.key});

  final OrderPlacedArgs args;

  /// Tracks the order that was just placed: its own screen when the kitchen
  /// already delivered it, its detail screen with the real status otherwise.
  Future<void> _track(BuildContext context, WidgetRef ref) async {
    final OrdersFeed feed = await ref.refresh(ordersProvider.future);
    Order? order;
    for (final Order row in <Order>[...feed.active, ...feed.past]) {
      if (row.number == args.number) {
        order = row;
      }
    }
    if (!context.mounted) {
      return;
    }
    if (order == null) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.orders);
      return;
    }
    if (order.isDelivered) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.orderDelivered,
        arguments: order.number,
      );
      return;
    }
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.orderDetail,
      arguments: order,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  Icons.receipt_long_outlined,
                  size: 44,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              const Text(
                AppStrings.orderPlacedTitle,
                textAlign: TextAlign.center,
                style: AppTypography.display,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Order #${args.number} · ${formatEgp(args.totalEgp)}',
                textAlign: TextAlign.center,
                style: AppTypography.bodyStrong,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppStrings.orderPlacedBody,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(height: 1.5),
              ),
              const Spacer(),
              PrimaryButton(
                label: AppStrings.trackOrder,
                labelColor: AppColors.white,
                onTap: () => _track(context, ref),
              ),
              const SizedBox(height: AppSpacing.md),
              SecondaryButton(
                label: AppStrings.backToHome,
                onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.main,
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
