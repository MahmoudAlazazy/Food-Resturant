import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/formatting/price_formatter.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../addresses/domain/entities/address.dart';
import '../../../addresses/presentation/state/addresses_providers.dart';
import '../../../addresses/presentation/widgets/address_card.dart';
import '../../../cart/domain/cart_state.dart';
import '../../../cart/presentation/state/cart_providers.dart';
import '../../../orders/presentation/pages/order_placed_page.dart';
import '../../domain/entities/checkout_options.dart';
import '../../domain/entities/payment_method.dart';
import '../../domain/entities/place_order_line.dart';
import '../state/checkout_providers.dart';
import '../widgets/checkout_choice_row.dart';
import '../widgets/checkout_empty_row.dart';
import '../widgets/checkout_section.dart';

/// Confirms the address, the payment and the totals, then places the order.
class CheckoutPage extends ConsumerWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CartState cart = ref.watch(cartValueProvider);
    final AsyncValue<CheckoutOptions> optionsValue = ref.watch(
      checkoutOptionsProvider,
    );
    final AsyncValue<List<Address>> addressesValue = ref.watch(
      addressesProvider,
    );
    final List<Address> addresses = addressesValue.value ?? const <Address>[];
    final String addressId = resolveAddressId(
      addresses,
      ref.watch(selectedAddressProvider),
    );
    final String paymentSelection = ref.watch(selectedPaymentProvider);
    final CheckoutState state = ref.watch(checkoutControllerProvider);

    Future<void> place() async {
      final String? number = await ref
          .read(checkoutControllerProvider.notifier)
          .place(
            lines: cart.lines
                .map(
                  (CartLine line) => PlaceOrderLine(
                    dishId: line.dishId,
                    size: line.sizeLabel,
                    quantity: line.quantity,
                  ),
                )
                .toList(),
            restaurantId: cart.restaurantId,
          );
      if (number == null || !context.mounted) {
        return;
      }
      ref.read(cartProvider.notifier).clear();
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.orderPlaced,
        arguments: OrderPlacedArgs(number: number, totalEgp: cart.totalEgp),
      );
    }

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
                      AppStrings.checkoutTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: AsyncView<CheckoutOptions>(
                value: optionsValue,
                onRetry: () => ref.invalidate(checkoutOptionsProvider),
                builder: (CheckoutOptions options) {
                  final String paymentId = resolvePaymentId(
                    options,
                    paymentSelection,
                  );
                  return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  CheckoutSection(
                    title: AppStrings.deliverTo,
                    child: Column(
                      children: <Widget>[
                        if (addresses.isEmpty)
                          CheckoutEmptyRow(
                            message: AppStrings.noAddressYet,
                            actionLabel: AppStrings.addAddress,
                            icon: Icons.add_location_alt_outlined,
                            onAction: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.addAddress),
                          ),
                        for (final Address address in addresses)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: AddressCard(
                              address: address,
                              selected: address.id == addressId,
                              showDefaultBadge: false,
                              onTap: () => ref
                                  .read(selectedAddressProvider.notifier)
                                  .select(address.id),
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () =>
                                Navigator.of(context).pushNamed(
                                  AppRoutes.addresses,
                                ),
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.xxs,
                              ),
                              child: Text(
                                AppStrings.manageAddresses,
                                style: AppTypography.captionStrong.copyWith(
                                  color: AppColors.primary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CheckoutSection(
                    title: AppStrings.paymentMethods,
                    child: Column(
                      children: <Widget>[
                        if (options.payments.isEmpty)
                          CheckoutEmptyRow(
                            message: AppStrings.noPaymentYet,
                            actionLabel: AppStrings.addCash,
                            icon: Icons.payments_outlined,
                            onAction: () => ref
                                .read(checkoutSetupProvider.notifier)
                                .addCashOnDelivery(AppStrings.cashOnDelivery),
                          ),
                        for (final PaymentMethod payment in options.payments)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: CheckoutChoiceRow(
                              icon: Icons.credit_card,
                              title: payment.brand,
                              subtitle: payment.last4.isEmpty
                                  ? AppStrings.payOnDelivery
                                  : '•••• ${payment.last4}',
                              selected: payment.id == paymentId,
                              onTap: () => ref
                                  .read(selectedPaymentProvider.notifier)
                                  .select(payment.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  CheckoutSection(
                    title: AppStrings.orderSummary,
                    child: Column(
                      children: <Widget>[
                        _TotalRow(
                          label: AppStrings.subtotal,
                          value: formatEgp(cart.subtotalEgp),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _TotalRow(
                          label: AppStrings.deliveryFee,
                          value: formatEgp(cart.deliveryFeeEgp),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _TotalRow(
                          label: AppStrings.total,
                          value: formatEgp(cart.totalEgp),
                          strong: true,
                        ),
                      ],
                    ),
                  ),
                  if (state.error != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Text(state.error!, style: AppTypography.authError),
                  ],
                  if (state.needsPhone) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    SecondaryButton(
                      label: AppStrings.openProfile,
                      icon: Icons.person_outline,
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.mainProfile),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    label: state.busy
                        ? AppStrings.placingOrder
                        : AppStrings.placeOrder,
                    height: 56,
                    labelColor: AppColors.white,
                    onTap: state.busy || addressId.isEmpty || paymentId.isEmpty
                        ? () {}
                        : place,
                  ),
                ],
              );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = strong
        ? AppTypography.cardTitle
        : AppTypography.body.copyWith(color: AppColors.textPrimary);
    return Row(
      children: <Widget>[
        Text(label, style: style),
        const Spacer(),
        Text(value, style: style),
      ],
    );
  }
}
