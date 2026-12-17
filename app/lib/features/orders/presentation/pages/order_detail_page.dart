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
import '../../domain/entities/order.dart';
import '../../domain/entities/orders_feed.dart';
import '../state/orders_providers.dart';
import '../state/reorder.dart';
import '../widgets/cancel_order_button.dart';
import '../widgets/order_detail_row.dart';
import '../widgets/order_item_tile.dart';
import '../widgets/order_status_pill.dart';

/// One order in detail: what was ordered, where it went, how it was paid.
class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({this.order, this.orderId = '', super.key});

  /// The order as the list already had it, when a row opened this screen.
  final Order? order;

  /// The id a link carries. It is looked up in the account's orders, and an
  /// order that is not there is said to be missing rather than invented.
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<OrdersFeed> feed = ref.watch(ordersProvider);
    final Order? source = order ?? _byId(feed.value, orderId);
    if (source == null) {
      return _OrderUnavailable(loading: feed.isLoading);
    }
    // The screen opened with a copy of the order; the feed holds its real
    // state, so a cancellation shows here as soon as it lands.
    final Order shown = latestOrder(feed.value, source);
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
                      child: AppImage(asset: shown.image),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          shown.restaurantName,
                          style: AppTypography.sectionTitle,
                        ),
                      ),
                      OrderStatusPill(status: shown.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Order #${shown.number}', style: AppTypography.body),
                  if (shown.placedAt != null)
                    Text(
                      '${AppStrings.placedOn} '
                      '${formatOrderTime(shown.placedAt!)}',
                      style: AppTypography.caption,
                    ),
                  if (shown.items.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.xl),
                    const Text(
                      AppStrings.items,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final OrderItem item in shown.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: OrderItemTile(item: item),
                      ),
                  ],
                  if (shown.hasAddress) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    const Text(
                      AppStrings.deliveryAddress,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OrderDetailRow(
                      icon: Icons.location_on_outlined,
                      title: shown.addressLabel,
                      subtitle: <String>[
                        shown.addressLine,
                        shown.addressCity,
                      ].where((String part) => part.isNotEmpty).join(', '),
                    ),
                  ],
                  if (shown.paymentLabel.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    const Text(
                      AppStrings.paymentMethod,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OrderDetailRow(
                      icon: Icons.credit_card,
                      title: shown.paymentLabel,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.card,
                    ),
                    child: Column(
                      children: <Widget>[
                        _MoneyRow(
                          label: AppStrings.subtotal,
                          amount: shown.subtotalEgp,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _MoneyRow(
                          label: AppStrings.deliveryFee,
                          amount: shown.deliveryFeeEgp,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Divider(color: AppColors.divider, height: 1),
                        ),
                        Row(
                          children: <Widget>[
                            const Text(
                              AppStrings.total,
                              style: AppTypography.bodyStrong,
                            ),
                            const Spacer(),
                            Text(
                              formatEgp(shown.totalEgp),
                              style: AppTypography.cardTitle,
                            ),
                          ],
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
                      if (!reorderOrder(ref, shown)) {
                        return;
                      }
                      Navigator.of(context).pushNamed(AppRoutes.mainCart);
                    },
                  ),
                  if (shown.canCancel) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    CancelOrderButton(orderId: shown.id),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The order with this id in the account's own list, if it is there.
Order? _byId(OrdersFeed? feed, String id) {
  if (feed == null || id.isEmpty) {
    return null;
  }
  for (final Order row in <Order>[...feed.active, ...feed.past]) {
    if (row.id == id) {
      return row;
    }
  }
  return null;
}

/// One line of the money card.
class _MoneyRow extends StatelessWidget {
  const _MoneyRow({required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(label, style: AppTypography.body),
        const Spacer(),
        Text(formatEgp(amount), style: AppTypography.bodyStrong),
      ],
    );
  }
}

/// An order that is not on this account: say so, and offer the list.
class _OrderUnavailable extends StatelessWidget {
  const _OrderUnavailable({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context) {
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
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.receipt_long_outlined,
                        size: 34,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        loading
                            ? AppStrings.loadingOrders
                            : AppStrings.orderNotOnAccount,
                        textAlign: TextAlign.center,
                        style: AppTypography.caption,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryButton(
                        label: AppStrings.myOrders,
                        onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRoutes.orders,
                          (Route<dynamic> route) => route.isFirst,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
