import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/date_formatter.dart';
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
import '../widgets/order_item_tile.dart';

/// One order in detail: what was ordered, where it went, how it was paid.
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
                      StatusPill(
                        label: order.isDelivered
                            ? AppStrings.delivered
                            : AppStrings.preparing,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Order #${order.number}', style: AppTypography.body),
                  if (order.placedAt != null)
                    Text(
                      '${AppStrings.placedOn} '
                      '${formatOrderTime(order.placedAt!)}',
                      style: AppTypography.caption,
                    ),
                  if (order.items.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.xl),
                    const Text(
                      AppStrings.items,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final OrderItem item in order.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: OrderItemTile(item: item),
                      ),
                  ],
                  if (order.hasAddress) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    const Text(
                      AppStrings.deliveryAddress,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _DetailRow(
                      icon: Icons.location_on_outlined,
                      title: order.addressLabel,
                      subtitle: <String>[
                        order.addressLine,
                        order.addressCity,
                      ].where((String part) => part.isNotEmpty).join(', '),
                    ),
                  ],
                  if (order.paymentLabel.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    const Text(
                      AppStrings.paymentMethod,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _DetailRow(
                      icon: Icons.credit_card,
                      title: order.paymentLabel,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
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

/// One labelled fact about the order, on the same surface as the cart lines.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final String? detail = subtitle;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppTypography.bodyStrong),
                if (detail != null && detail.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(detail, style: AppTypography.caption),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
