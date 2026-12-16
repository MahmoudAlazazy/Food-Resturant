import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../checkout/domain/entities/checkout_options.dart';
import '../../../checkout/domain/entities/payment_method.dart';
import '../../../checkout/presentation/state/checkout_providers.dart';
import '../../../checkout/presentation/widgets/checkout_choice_row.dart';
import '../../../checkout/presentation/widgets/payment_method_dialog.dart';

/// The saved ways to pay.
class PaymentMethodsPage extends ConsumerWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CheckoutOptions> optionsValue = ref.watch(
      checkoutOptionsProvider,
    );
    final String selection = ref.watch(selectedPaymentProvider);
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
                      AppStrings.paymentMethodsTitle,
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
                  final String selected = resolvePaymentId(options, selection);
                  return ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                children: <Widget>[
                  for (final PaymentMethod payment in options.payments)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadii.card,
                        ),
                        child: CheckoutChoiceRow(
                          icon: Icons.credit_card,
                          title: payment.brand,
                          subtitle: payment.last4.isEmpty
                              ? AppStrings.payOnDelivery
                              : '•••• ${payment.last4}',
                          selected: payment.id == selected,
                          onTap: () => ref
                              .read(selectedPaymentProvider.notifier)
                              .select(payment.id),
                          trailing: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showPaymentMethodDialog(context, payment),
                            child: const Padding(
                              padding: EdgeInsets.all(AppSpacing.xxs),
                              child: Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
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
