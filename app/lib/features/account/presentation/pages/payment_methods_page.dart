import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/async_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../../checkout/domain/entities/checkout_options.dart';
import '../../../checkout/domain/entities/payment_method.dart';
import '../../../checkout/presentation/state/checkout_providers.dart';
import '../../../checkout/presentation/widgets/checkout_choice_row.dart';
import '../../../checkout/presentation/widgets/payment_method_dialog.dart';

/// The saved ways to pay.
///
/// The list is the account's: the API keeps a card or a cash-on-delivery row
/// per shopper, so a signed out shopper is told to sign in rather than shown an
/// empty screen with nothing to do.
class PaymentMethodsPage extends ConsumerWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<CheckoutOptions> optionsValue = ref.watch(
      checkoutOptionsProvider,
    );
    final String selection = ref.watch(selectedPaymentProvider);
    final bool signedIn = ref.watch(sessionUserProvider)?.email != null;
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
              child: signedIn
                  ? AsyncView<CheckoutOptions>(
                      value: optionsValue,
                      onRetry: () => ref.invalidate(checkoutOptionsProvider),
                      builder: (CheckoutOptions options) =>
                          _SavedMethods(options: options, selection: selection),
                    )
                  : const _SignedOut(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Every saved method, with the one action that adds another.
class _SavedMethods extends ConsumerWidget {
  const _SavedMethods({required this.options, required this.selection});

  final CheckoutOptions options;
  final String selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String selected = resolvePaymentId(options, selection);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        if (options.payments.isEmpty)
          const _EmptyState(
            title: AppStrings.noPaymentYet,
            body: AppStrings.paymentMethodsEmptyBody,
            icon: Icons.credit_card_off_outlined,
          ),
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
                onTap: () =>
                    ref.read(selectedPaymentProvider.notifier).select(payment.id),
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
        const SizedBox(height: AppSpacing.lg),
        _AddCashRow(
          onAdd: () => ref
              .read(checkoutSetupProvider.notifier)
              .addCashOnDelivery(AppStrings.cashOnDelivery),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(AppStrings.paymentMethodsCardsNote, style: AppTypography.caption),
      ],
    );
  }
}

/// Adds the one method the API can create without card details.
class _AddCashRow extends ConsumerWidget {
  const _AddCashRow({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CheckoutSetupState state = ref.watch(checkoutSetupProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PrimaryButton(
          label: state.busy ? AppStrings.savingChanges : AppStrings.addCash,
          icon: Icons.payments_outlined,
          muted: state.busy,
          onTap: state.busy ? () {} : onAdd,
        ),
        if (state.error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            state.error!,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: AppColors.danger),
          ),
        ],
      ],
    );
  }
}

/// A screen with nothing in it still says what to do next.
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 34, color: AppColors.textSecondary),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.cardTitle.copyWith(fontSize: 16),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            body,
            textAlign: TextAlign.center,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}

/// Methods belong to an account, so this is the honest state for a guest.
class _SignedOut extends StatelessWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        const _EmptyState(
          title: AppStrings.paymentMethodsSignedOutTitle,
          body: AppStrings.paymentMethodsSignedOutBody,
          icon: Icons.person_outline_rounded,
        ),
        PrimaryButton(
          label: AppStrings.onboardingSignIn,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.login),
        ),
      ],
    );
  }
}
