import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/empty_tab_view.dart';
import '../../domain/cart_state.dart';
import '../state/cart_providers.dart';

/// Cart tab. The reference design has no cart screen, so this lists the lines
/// that were added from the product screen.
class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CartState cart = ref.watch(cartProvider);
    if (cart.lines.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: EmptyTabView(
          icon: Icons.shopping_cart_outlined,
          title: 'Your cart is empty',
          message: 'Add a dish from the menu and it will show up here.',
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: <Widget>[
            const Text('Cart', style: AppTypography.screenTitle),
            const SizedBox(height: 16),
            for (final CartLine line in cart.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadii.tile,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(line.name, style: AppTypography.cardTitle),
                            const SizedBox(height: 4),
                            Text(
                              '${line.sizeLabel} \u00b7 ${line.quantity}',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatDzd(line.totalDzd),
                        style: AppTypography.price,
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                const Text('Total', style: AppTypography.sectionTitle),
                const Spacer(),
                Text(
                  formatDzd(cart.totalDzd),
                  style: AppTypography.sectionTitle,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
