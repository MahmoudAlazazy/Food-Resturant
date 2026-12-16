import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/domain/entities/orders_feed.dart';
import '../state/orders_providers.dart';
import '../state/reorder.dart';
import '../widgets/order_card.dart';

/// Orders screen with the active and past tabs.
class YourOrdersPage extends ConsumerWidget {
  const YourOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OrdersTab tab = ref.watch(ordersTabProvider);
    // The count on the Active tab is the number of orders still on their way,
    // read from the same feed the list below renders.
    final int activeCount =
        ref.watch(ordersProvider).value?.active.length ?? 0;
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
                      AppStrings.yourOrders,
                      textAlign: TextAlign.center,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: AppSpacing.screen,
              child: SegmentedTabs(
                labels: <String>[
                  AppStrings.activeTabLabel(activeCount),
                  AppStrings.pastTab,
                ],
                selectedIndex: tab.index,
                onChanged: (int index) => ref
                    .read(ordersTabProvider.notifier)
                    .select(OrdersTab.values[index]),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: AsyncView<OrdersFeed>(
                value: ref.watch(ordersProvider),
                onRetry: () => ref.invalidate(ordersProvider),
                builder: (OrdersFeed feed) {
                  final List<Order> orders =
                      tab == OrdersTab.past ? feed.past : feed.active;
                  if (orders.isEmpty) {
                    return _NoOrders(past: tab == OrdersTab.past);
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                    itemCount: orders.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 14),
                    itemBuilder: (BuildContext context, int index) => OrderCard(
                      order: orders[index],
                      onOrderAgain: () {
                        if (!reorderOrder(ref, orders[index])) {
                          return;
                        }
                        Navigator.of(context).pushNamed(AppRoutes.mainCart);
                      },
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.orderDetail,
                        arguments: orders[index],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(
        currentIndex: -1,
        onTap: _noop,
      ),
    );
  }

  static void _noop(int index) {}
}

class _NoOrders extends StatelessWidget {
  const _NoOrders({required this.past});

  final bool past;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        past ? AppStrings.noPastOrders : AppStrings.noActiveOrders,
        style: AppTypography.body,
      ),
    );
  }
}
