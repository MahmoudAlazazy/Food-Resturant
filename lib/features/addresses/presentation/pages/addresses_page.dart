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
import '../../domain/entities/address.dart';
import '../state/addresses_providers.dart';
import '../widgets/address_card.dart';

/// The saved addresses, and which one checkout uses.
class AddressesPage extends ConsumerWidget {
  const AddressesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Address>> addresses = ref.watch(addressesProvider);
    final String selected = resolveAddressId(
      addresses.value ?? const <Address>[],
      ref.watch(selectedAddressProvider),
    );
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
                      AppStrings.addressesTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: AsyncView<List<Address>>(
                value: addresses,
                onRetry: () => ref.invalidate(addressesProvider),
                builder: (List<Address> list) => _AddressesBody(
                  addresses: list,
                  selected: selected,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                0,
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
              ),
              child: PrimaryButton(
                label: AppStrings.addNewAddress,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.addAddress),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressesBody extends ConsumerWidget {
  const _AddressesBody({required this.addresses, required this.selected});

  final List<Address> addresses;
  final String selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.xl,
        AppSpacing.screenHorizontal,
        AppSpacing.lg,
      ),
      children: <Widget>[
        const Text(AppStrings.savedAddresses, style: AppTypography.sectionTitle),
        const SizedBox(height: AppSpacing.md),
        if (addresses.isEmpty)
          const Text(AppStrings.noAddressYet, style: AppTypography.body),
        for (final Address address in addresses)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: AddressCard(
              address: address,
              selected: address.id == selected,
              onTap: () {
                ref.read(selectedAddressProvider.notifier).select(address.id);
                ref.read(addressesProvider.notifier).makeDefault(address.id);
              },
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          AppStrings.addressNote,
          style: AppTypography.caption.copyWith(height: 1.45),
        ),
      ],
    );
  }
}
