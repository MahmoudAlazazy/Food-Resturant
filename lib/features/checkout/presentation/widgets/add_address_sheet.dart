import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../state/checkout_providers.dart';

/// Collects the first delivery address of an account that has none yet.
Future<void> showAddAddressSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceBar,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
    ),
    builder: (BuildContext context) => const _AddAddressSheet(),
  );
}

class _AddAddressSheet extends ConsumerStatefulWidget {
  const _AddAddressSheet();

  @override
  ConsumerState<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends ConsumerState<_AddAddressSheet> {
  final TextEditingController _label = TextEditingController(text: 'Home');
  final TextEditingController _line = TextEditingController();
  final TextEditingController _city = TextEditingController();

  String? _fieldError;

  @override
  void initState() {
    super.initState();
    for (final TextEditingController controller in <TextEditingController>[
      _label,
      _line,
      _city,
    ]) {
      controller.addListener(_clearErrors);
    }
  }

  /// The message goes away as soon as the shopper starts fixing the field.
  void _clearErrors() {
    if (_fieldError == null && ref.read(checkoutSetupProvider).error == null) {
      return;
    }
    setState(() => _fieldError = null);
    ref.read(checkoutSetupProvider.notifier).clearError();
  }

  /// Names the field that is missing before the request is even sent.
  String? _missingField() {
    if (_label.text.trim().isEmpty) {
      return AppStrings.addressLabelRequired;
    }
    if (_line.text.trim().isEmpty) {
      return AppStrings.addressLineRequired;
    }
    if (_city.text.trim().isEmpty) {
      return AppStrings.addressCityRequired;
    }
    return null;
  }

  @override
  void dispose() {
    _label.dispose();
    _line.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String? missing = _missingField();
    if (missing != null) {
      setState(() => _fieldError = missing);
      return;
    }
    final bool saved = await ref
        .read(checkoutSetupProvider.notifier)
        .addAddress(
          label: _label.text.trim(),
          line: _line.text.trim(),
          city: _city.text.trim(),
        );
    if (saved && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final CheckoutSetupState state = ref.watch(checkoutSetupProvider);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.lg,
          AppSpacing.screenHorizontal,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(AppStrings.addAddress, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.lg),
            _SheetField(controller: _label, hint: AppStrings.addressLabel),
            const SizedBox(height: AppSpacing.md),
            _SheetField(controller: _line, hint: AppStrings.addressLine),
            const SizedBox(height: AppSpacing.md),
            _SheetField(controller: _city, hint: AppStrings.addressCity),
            if (_fieldError ?? state.error case final String message) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Text(message, style: AppTypography.authError),
            ],
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: AppStrings.save,
              labelColor: AppColors.white,
              height: 52,
              onTap: state.busy ? () {} : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: AppTypography.bodyStrong,
      decoration: InputDecoration(hintText: hint),
    );
  }
}
