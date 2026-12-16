import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../domain/entities/payment_method.dart';
import '../state/payment_methods_providers.dart';

/// Renames, defaults or deletes one saved card, on the app's own surface.
Future<void> showPaymentMethodDialog(
  BuildContext context,
  PaymentMethod payment,
) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.overlay,
    builder: (BuildContext context) => _PaymentMethodDialog(payment: payment),
  );
}

class _PaymentMethodDialog extends ConsumerStatefulWidget {
  const _PaymentMethodDialog({required this.payment});

  final PaymentMethod payment;

  @override
  ConsumerState<_PaymentMethodDialog> createState() =>
      _PaymentMethodDialogState();
}

class _PaymentMethodDialogState extends ConsumerState<_PaymentMethodDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.payment.brand,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PaymentMethodEditState state = ref.watch(paymentMethodEditProvider);
    final String? error = state.error;
    final String subtitle = widget.payment.last4.isEmpty
        ? AppStrings.payOnDelivery
        : '•••• ${widget.payment.last4}';
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              AppStrings.editPaymentMethod,
              style: AppTypography.sectionTitle,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(subtitle, style: AppTypography.caption),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              AppStrings.paymentNameLabel,
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceInput,
                borderRadius: AppRadii.tile,
              ),
              child: TextField(
                controller: _name,
                style: AppTypography.body,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: AppStrings.paymentNameHint,
                ),
              ),
            ),
            if (!widget.payment.isDefault) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: state.busy ? null : _makeDefault,
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.star_outline,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      AppStrings.makePaymentDefault,
                      style: AppTypography.body.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (error != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(
                error,
                style: AppTypography.caption.copyWith(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: state.busy
                  ? AppStrings.savingChanges
                  : AppStrings.saveChanges,
              onTap: state.busy ? () {} : _save,
              labelColor: AppColors.white,
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: AppStrings.deletePaymentMethod,
              icon: Icons.delete_outline,
              labelColor: AppColors.danger,
              onTap: state.busy ? () {} : _delete,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _makeDefault() async {
    final bool done = await ref
        .read(paymentMethodEditProvider.notifier)
        .makeDefault(widget.payment.id);
    if (done && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty || name == widget.payment.brand) {
      Navigator.of(context).pop();
      return;
    }
    final bool done = await ref
        .read(paymentMethodEditProvider.notifier)
        .rename(widget.payment.id, name);
    if (done && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: AppStrings.deletePaymentTitle,
      body: AppStrings.deletePaymentBody(widget.payment.brand),
      confirmLabel: AppStrings.deletePaymentMethod,
      cancelLabel: AppStrings.keepOrder,
    );
    if (!confirmed) {
      return;
    }
    final bool done = await ref
        .read(paymentMethodEditProvider.notifier)
        .remove(widget.payment.id);
    if (done && mounted) {
      Navigator.of(context).pop();
    }
  }
}
