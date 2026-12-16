import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/repository_providers.dart';
import '../../data/datasources/place_storage.dart';
import '../../data/repositories/api_locations_repository.dart';
import '../../domain/entities/place.dart';
import '../../domain/repositories/locations_repository.dart';

final locationsRepositoryProvider = Provider<LocationsRepository>(
  (ref) => ApiLocationsRepository(ref.watch(apiClientProvider)),
);

final placeStorageProvider = Provider<PlaceStorage>((ref) => const PlaceStorage());

/// The whole tree: 27 governorates, each with its units.
final locationsTreeProvider = FutureProvider<List<Governorate>>(
  (ref) => ref.watch(locationsRepositoryProvider).tree(),
);

/// The area the shopper picked, remembered across launches.
final selectedPlaceProvider =
    NotifierProvider<SelectedPlaceNotifier, PlaceSelection>(
      SelectedPlaceNotifier.new,
    );

class SelectedPlaceNotifier extends Notifier<PlaceSelection> {
  @override
  PlaceSelection build() {
    unawaited(_restore());
    return PlaceSelection.all;
  }

  Future<void> _restore() async {
    final PlaceSelection saved = await ref.read(placeStorageProvider).read();
    if (saved.governorateId != null) {
      state = saved;
    }
  }

  Future<void> choose(PlaceSelection place) async {
    state = place;
    await ref.read(placeStorageProvider).write(place);
  }

  /// Back to the whole country, used by the empty state.
  Future<void> clear() => choose(PlaceSelection.all);
}
