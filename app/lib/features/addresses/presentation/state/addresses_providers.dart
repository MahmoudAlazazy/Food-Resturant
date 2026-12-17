import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../auth/presentation/state/auth_providers.dart';
import '../../data/datasources/device_location_geolocator.dart';
import '../../data/datasources/nominatim_geocoding.dart';
import '../../data/repositories/api_addresses_repository.dart';
import '../../domain/entities/address.dart';
import '../../domain/entities/address_draft.dart';
import '../../domain/entities/place_address.dart';
import '../../domain/repositories/addresses_repository.dart';
import '../../domain/repositories/device_location.dart';

final geocodingProvider = Provider<NominatimGeocoding>(
  (ref) => NominatimGeocoding(),
);

final addressesRepositoryProvider = Provider<AddressesRepository>(
  (ref) => ApiAddressesRepository(
    ref.watch(apiClientProvider),
    ref.watch(geocodingProvider),
  ),
);

final deviceLocationProvider = Provider<DeviceLocation>(
  (ref) => const GeolocatorDeviceLocation(),
);

/// The account's saved addresses; empty until a session exists.
final addressesProvider =
    AsyncNotifierProvider<AddressesNotifier, List<Address>>(
      AddressesNotifier.new,
    );

/// The address the shopper picked, or '' for the default one.
final selectedAddressProvider = NotifierProvider<SelectedAddress, String>(
  SelectedAddress.new,
);

class SelectedAddress extends Notifier<String> {
  @override
  String build() => '';

  void select(String id) => state = id;
}

/// The address checkout uses: the picked one, else the default, else the first.
String resolveAddressId(List<Address> addresses, String selected) {
  if (addresses.isEmpty) {
    return '';
  }
  for (final Address address in addresses) {
    if (address.id == selected) {
      return address.id;
    }
  }
  for (final Address address in addresses) {
    if (address.isDefault) {
      return address.id;
    }
  }
  return addresses.first.id;
}

class AddressesNotifier extends AsyncNotifier<List<Address>> {
  @override
  Future<List<Address>> build() async {
    // The list belongs to the shopper who is signed in: a different account
    // must not open the addresses of the previous one.
    if (!ref.watch(signedInProvider) ||
        ref.watch(sessionUserProvider)?.email == null) {
      return const <Address>[];
    }
    return ref.watch(addressesRepositoryProvider).list();
  }

  AddressesRepository get _repository => ref.read(addressesRepositoryProvider);

  Future<bool> save({String? id, required AddressDraft draft}) {
    return _run(() async {
      if (id == null) {
        await _repository.create(draft);
      } else {
        await _repository.update(id, draft);
      }
    });
  }

  Future<bool> makeDefault(String id) {
    return _run(() => _repository.setDefault(id));
  }

  Future<bool> remove(String id) {
    return _run(() => _repository.delete(id));
  }

  Future<PlaceAddress> locate({required double lat, required double lng}) {
    return _repository.locate(lat: lat, lng: lng);
  }

  /// Runs a write, then reloads the list so every screen shows the new state.
  Future<bool> _run(Future<void> Function() write) async {
    try {
      await write();
      state = AsyncData<List<Address>>(await _repository.list());
      return true;
    } on AppFailure catch (failure) {
      state = AsyncError<List<Address>>(failure, StackTrace.current);
      return false;
    }
  }
}

/// Busy flag and last failure of the add address form.
class AddressFormState {
  const AddressFormState({this.busy = false, this.error});

  final bool busy;
  final String? error;
}

final addressFormProvider =
    NotifierProvider<AddressFormController, AddressFormState>(
      AddressFormController.new,
    );

class AddressFormController extends Notifier<AddressFormState> {
  @override
  AddressFormState build() => const AddressFormState();

  Future<bool> save({String? id, required AddressDraft draft}) async {
    state = const AddressFormState(busy: true);
    final bool saved = await ref
        .read(addressesProvider.notifier)
        .save(id: id, draft: draft);
    if (!saved) {
      final Object? failure = ref.read(addressesProvider).error;
      state = AddressFormState(
        error: failure is AppFailure ? failure.message : null,
      );
      return false;
    }
    state = const AddressFormState();
    return true;
  }

  /// Drops a message the shopper has already acted on.
  void clearError() {
    if (state.error != null) {
      state = AddressFormState(busy: state.busy);
    }
  }
}
