import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/address.dart';
import '../../domain/entities/address_draft.dart';
import '../../domain/entities/location_fix.dart';
import '../../domain/entities/place_address.dart';
import '../state/addresses_providers.dart';
import '../widgets/address_map.dart';
import '../widgets/address_text_field.dart';
import '../widgets/label_chips.dart';
import '../widgets/located_place_row.dart';

/// Where the shopper drops the pin and fills in the rest of the address.
class AddAddressPage extends ConsumerStatefulWidget {
  const AddAddressPage({super.key});

  @override
  ConsumerState<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends ConsumerState<AddAddressPage> {
  static const LatLng _start = LatLng(36.7538, 3.0588);
  static const Duration _restBeforeLookup = Duration(milliseconds: 700);

  final MapController _map = MapController();
  final TextEditingController _line = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _details = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  LatLng _center = _start;
  PlaceAddress _place = const PlaceAddress();
  AddressLabel _label = AddressLabel.home;
  bool _locating = false;
  String? _missing;
  String? _notice;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    for (final TextEditingController field in <TextEditingController>[
      _line,
      _city,
      _details,
      _notes,
    ]) {
      field.addListener(_clearMissing);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    for (final TextEditingController field in <TextEditingController>[
      _line,
      _city,
      _details,
      _notes,
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  /// The message goes away as soon as the shopper starts fixing the field.
  void _clearMissing() {
    if (_missing == null && ref.read(addressFormProvider).error == null) {
      return;
    }
    setState(() => _missing = null);
    ref.read(addressFormProvider.notifier).clearError();
  }

  void _moved(LatLng center) {
    _center = center;
    _debounce?.cancel();
    _debounce = Timer(_restBeforeLookup, _lookUp);
  }

  Future<void> _lookUp() async {
    setState(() => _locating = true);
    final PlaceAddress place = await ref
        .read(addressesProvider.notifier)
        .locate(lat: _center.latitude, lng: _center.longitude);
    if (!mounted) {
      return;
    }
    setState(() {
      _locating = false;
      _place = place;
      if (_line.text.trim().isEmpty && place.street.isNotEmpty) {
        _line.text = place.street;
      }
      if (_city.text.trim().isEmpty && place.city.isNotEmpty) {
        _city.text = place.city;
      }
    });
  }

  Future<void> _myLocation() async {
    setState(() => _notice = null);
    final LocationFix? fix = await ref.read(deviceLocationProvider).current();
    if (!mounted) {
      return;
    }
    if (fix == null) {
      setState(() => _notice = AppStrings.addressLocationDenied);
      return;
    }
    final LatLng point = LatLng(fix.lat, fix.lng);
    _map.move(point, 16);
    _moved(point);
  }

  Future<void> _save() async {
    final String? missing = _firstMissing();
    if (missing != null) {
      setState(() => _missing = missing);
      return;
    }
    final bool saved = await ref
        .read(addressFormProvider.notifier)
        .save(
          draft: AddressDraft(
            label: _label.api,
            line: _line.text.trim(),
            city: _city.text.trim(),
            details: _details.text.trim(),
            notes: _notes.text.trim(),
            lat: _center.latitude,
            lng: _center.longitude,
          ),
        );
    if (saved && mounted) {
      Navigator.of(context).pop();
    }
  }

  static void _noop() {}

  String? _firstMissing() {
    if (_line.text.trim().isEmpty) {
      return AppStrings.addressLineRequired;
    }
    if (_city.text.trim().isEmpty) {
      return AppStrings.addressCityRequired;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AddressFormState form = ref.watch(addressFormProvider);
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
                      AppStrings.addAddressTitle,
                      textAlign: TextAlign.center,
                      style: AppTypography.screenTitle,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.lg,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                ),
                children: <Widget>[
                  AddressMap(
                    center: _start,
                    controller: _map,
                    onMoved: _moved,
                    onMyLocation: _myLocation,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LocatedPlaceRow(
                    text: _place.isEmpty
                        ? ''
                        : (_place.display.isEmpty
                              ? _place.street
                              : _place.display),
                    busy: _locating,
                    onChange: _lookUp,
                  ),
                  if (_notice != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.sm),
                    Text(_notice!, style: AppTypography.authError),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  const Text(AppStrings.addressLabel, style: AppTypography.label),
                  const SizedBox(height: AppSpacing.sm),
                  LabelChips(
                    selected: _label,
                    onChanged: (AddressLabel label) =>
                        setState(() => _label = label),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AddressTextField(
                    controller: _line,
                    hint: AppStrings.addressLine,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AddressTextField(
                    controller: _city,
                    hint: AppStrings.addressCity,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AddressTextField(
                    controller: _details,
                    hint: AppStrings.addressDetailsHint,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AddressTextField(
                    controller: _notes,
                    hint: AppStrings.addressNotesHint,
                  ),
                  if (_missing != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Text(_missing!, style: AppTypography.authError),
                  ],
                  if (form.error != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Text(form.error!, style: AppTypography.authError),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
              ),
              child: PrimaryButton(
                label: form.busy
                    ? AppStrings.savingAddress
                    : AppStrings.saveAddress,
                onTap: form.busy ? _noop : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
