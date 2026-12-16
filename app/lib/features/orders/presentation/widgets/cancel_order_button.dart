import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../state/cancel_order.dart';

/// The destructive action under the order, with the confirmation it needs.
class CancelOrderButton extends ConsumerWidget {
  const CancelOrderButton({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CancelOrderState state = ref.watch(cancelOrderProvider);
    final String? error = state.error;
    return Column(
      children: <Widget>[
        SecondaryButton(
          label: state.busy
              ? AppStrings.cancellingOrder
              : AppStrings.cancelOrder,
          icon: Icons.close,
          labelColor: AppColors.danger,
          onTap: () => _ask(context, ref),
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            error,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: AppColors.danger),
          ),
        ],
      ],
    );
  }

  Future<void> _ask(BuildContext context, WidgetRef ref) async {
    if (ref.read(cancelOrderProvider).busy) {
      return;
    }
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: AppStrings.cancelOrderTitle,
      body: AppStrings.cancelOrderBody,
      confirmLabel: AppStrings.cancelOrder,
      cancelLabel: AppStrings.keepOrder,
    );
    if (!confirmed) {
      return;
    }
    await ref.read(cancelOrderProvider.notifier).cancel(orderId);
  }
}
