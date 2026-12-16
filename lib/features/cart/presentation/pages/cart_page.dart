import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/empty_tab_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/cart_state.dart';
import '../state/cart_providers.dart';
import '../widgets/cart_line_tile.dart';
import '../widgets/cart_summary.dart';
import '../widgets/promo_field.dart';

/// Cart tab: the added dishes, the promo row, the totals and checkout.
class CartPage extends ConsumerWidget {
  const CartPage({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CartState cart = ref.watch(cartProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                0,
              ),
              child: Row(
                children: <Widget>[
                  CircleIconButton(
                    icon: Icons.arrow_back_ios_new,
                    iconSize: 16,
                    size: 44,
                    background: AppColors.surfaceMuted,
                    onTap: onBack,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        AppStrings.cartTitle,
                        style: AppTypography.screenTitle.copyWith(
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  CircleIconButton(
                    icon: Icons.delete_outline,
                    iconSize: 20,
                    size: 44,
                    background: AppColors.surfaceMuted,
                    onTap: () => ref.read(cartProvider.notifier).clear(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: cart.isEmpty
                  ? const EmptyTabView(
                      icon: Icons.shopping_cart_outlined,
                      title: 'Your cart is empty',
                      message:
                          'Add a dish from the menu and it will show up here.',
                    )
                  : Column(
                      children: <Widget>[
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.screenHorizontal,
                              0,
                              AppSpacing.screenHorizontal,
                              AppSpacing.lg,
                            ),
                            children: <Widget>[
                              for (final CartLine line in cart.lines)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.md,
                                  ),
                                  child: CartLineTile(
                                    line: line,
                                    onRemove: () => ref
                                        .read(cartProvider.notifier)
                                        .remove(line.dishId, line.sizeLabel),
                                    onIncrement: () => ref
                                        .read(cartProvider.notifier)
                                        .increment(line.dishId, line.sizeLabel),
                                    onDecrement: () => ref
                                        .read(cartProvider.notifier)
                                        .decrement(line.dishId, line.sizeLabel),
                                  ),
                                ),
                              const PromoField(),
                            ],
                          ),
                        ),
                        // Pinned under the list so the totals and the checkout
                        // button stay reachable however many lines the cart has.
                        ColoredBox(
                          color: AppColors.background,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.screenHorizontal,
                              AppSpacing.md,
                              AppSpacing.screenHorizontal,
                              AppSpacing.lg,
                            ),
                            child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              CartSummary(cart: cart),
                              const SizedBox(height: AppSpacing.lg),
                              PrimaryButton(
                                label: AppStrings.checkout,
                                icon: Icons.shopping_cart_outlined,
                                height: 56,
                                onTap: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.checkout),
                              ),
                              ],
                            ),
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
