import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/cart_state.dart';

/// Subtotal, delivery fee and total of the cart.
class CartSummary extends StatelessWidget {
  const CartSummary({required this.cart, super.key});

  final CartState cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
      ),
      child: Column(
        children: <Widget>[
          _SummaryRow(
            label: AppStrings.subtotal,
            value: formatEgp(cart.subtotalEgp),
          ),
          const SizedBox(height: AppSpacing.md),
          _SummaryRow(
            label: AppStrings.deliveryFee,
            value: formatEgp(cart.deliveryFeeEgp),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(color: AppColors.divider, height: 1),
          ),
          _SummaryRow(
            label: AppStrings.total,
            value: formatEgp(cart.totalEgp),
            emphasised: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasised = false,
  });

  final String label;
  final String value;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final TextStyle labelStyle = emphasised
        ? AppTypography.listTitle
        : AppTypography.body.copyWith(fontSize: 15);
    final TextStyle valueStyle = emphasised
        ? AppTypography.listTitle
        : AppTypography.bodyStrong.copyWith(fontSize: 15);
    return Row(
      children: <Widget>[
        Text(
          label,
          style: labelStyle.copyWith(
            color: emphasised ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(value, style: valueStyle),
      ],
    );
  }
}
