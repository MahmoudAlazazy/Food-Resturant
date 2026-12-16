import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../state/phone_providers.dart';

/// The number the kitchen calls, filled and edited from the profile.
class ProfilePhoneCard extends ConsumerStatefulWidget {
  const ProfilePhoneCard({required this.phone, super.key});

  final String phone;

  @override
  ConsumerState<ProfilePhoneCard> createState() => _ProfilePhoneCardState();
}

class _ProfilePhoneCardState extends ConsumerState<ProfilePhoneCard> {
  late final TextEditingController _field = TextEditingController(
    text: widget.phone,
  );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PhoneFormState state = ref.watch(phoneFormProvider);
    final String? message = state.invalid
        ? AppStrings.invalidPhone
        : state.error;
    final bool canSave = !state.busy && _field.text.trim() != widget.phone;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            AppStrings.phoneNumber,
            style: AppTypography.bodyStrong,
          ),
          const SizedBox(height: AppSpacing.xxs),
          const Text(AppStrings.phoneHelp, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.md),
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
              controller: _field,
              keyboardType: TextInputType.phone,
              style: AppTypography.body,
              onChanged: (_) {
                ref.read(phoneFormProvider.notifier).clearMessage();
                setState(() {});
              },
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: AppStrings.phoneHint,
              ),
            ),
          ),
          if (message != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              style: AppTypography.caption.copyWith(color: AppColors.danger),
            ),
          ],
          if (state.saved) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.phoneSaved,
              style: AppTypography.caption.copyWith(color: AppColors.primary),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: state.busy ? AppStrings.savingChanges : AppStrings.savePhone,
            height: 46,
            labelColor: AppColors.white,
            onTap: canSave ? _save : () {},
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final bool saved = await ref
        .read(phoneFormProvider.notifier)
        .save(_field.text);
    if (!saved || !mounted) {
      return;
    }
    final String stored = _field.text.trim();
    _field.text = stored;
  }
}
