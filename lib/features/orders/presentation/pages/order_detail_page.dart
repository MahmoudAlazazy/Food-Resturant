import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/status_pill.dart';
import '../../domain/entities/order.dart';
import '../state/reorder.dart';

/// One order in detail.
class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({required this.order, super.key});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: <Widget>[
                  AppBackButton(onTap: () => Navigator.of(context).pop()),
                  const Expanded(
                    child: Text(
                      AppStrings.orderDetails,
                      textAlign: TextAlign.center,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  ClipRRect(
                    borderRadius: AppRadii.card,
                    child: SizedBox(
                      height: 200,
                      child: AppImage(asset: order.image),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          order.restaurantName,
                          style: AppTypography.sectionTitle,
                        ),
                      ),
                      if (order.isDelivered)
                        const StatusPill(label: AppStrings.delivered),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Order #${order.number}', style: AppTypography.body),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.card,
                    ),
                    child: Row(
                      children: <Widget>[
                        const Text(
                          AppStrings.total,
                          style: AppTypography.bodyStrong,
                        ),
                        const Spacer(),
                        Text(
                          formatEgp(order.totalEgp),
                          style: AppTypography.cardTitle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    label: AppStrings.orderAgain,
                    icon: Icons.refresh,
                    labelColor: AppColors.white,
                    onTap: () {
                      if (!reorderOrder(ref, order)) {
                        return;
                      }
                      Navigator.of(context).pushNamed(AppRoutes.mainCart);
                    },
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
