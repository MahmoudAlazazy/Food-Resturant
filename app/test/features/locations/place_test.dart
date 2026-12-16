import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madar_food/features/locations/data/datasources/place_storage.dart';
import 'package:madar_food/features/locations/domain/entities/place.dart';
import 'package:madar_food/features/locations/presentation/state/place_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 20));

const Governorate _sohag = Governorate(
  id: 'gov-24',
  nameAr: 'سوهاج',
  nameEn: 'Sohag',
  units: <PlaceUnit>[
    PlaceUnit(
      id: 'gov-24-c-1',
      governorateId: 'gov-24',
      nameAr: 'سوهاج',
      nameEn: 'Sohag',
      type: PlaceUnitType.markaz,
    ),
    PlaceUnit(
      id: 'gov-24-c-14',
      governorateId: 'gov-24',
      nameAr: 'قسم أول سوهاج',
      nameEn: 'Qism Awwal Sohag',
      type: PlaceUnitType.qism,
    ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('a governorate alone means the whole governorate', () {
    final PlaceSelection place = PlaceSelection.all.withGovernorate(_sohag);
    expect(place.governorateId, 'gov-24');
    expect(place.unitId, isNull);
    expect(place.label, 'Sohag');
  });

  test('a unit narrows the label and keeps its governorate', () {
    final PlaceSelection place = PlaceSelection.all
        .withGovernorate(_sohag)
        .withUnit(_sohag.unitsOf(PlaceUnitType.qism).single);
    expect(place.governorateId, 'gov-24');
    expect(place.unitId, 'gov-24-c-14');
    expect(place.label, 'Qism Awwal Sohag');
  });

  test('the names follow the interface language', () {
    const Locale english = Locale('en');
    const Locale arabic = Locale('ar');
    expect(_sohag.nameFor(english), 'Sohag');
    expect(_sohag.nameFor(arabic), 'سوهاج');
    expect(_sohag.units[1].nameFor(english), 'Qism Awwal Sohag');
    expect(_sohag.units[1].nameFor(arabic), 'قسم أول سوهاج');
  });

  test('the units of a governorate are grouped by type', () {
    expect(_sohag.unitsOf(PlaceUnitType.markaz).length, 1);
    expect(_sohag.unitsOf(PlaceUnitType.qism).length, 1);
    expect(_sohag.presentTypes, <PlaceUnitType>[PlaceUnitType.markaz, PlaceUnitType.qism]);
  });

  test('the picked place is saved and read back after a reload', () async {
    const PlaceStorage storage = PlaceStorage();
    await storage.write(
      PlaceSelection.all.withGovernorate(_sohag).withUnit(_sohag.units[1]),
    );
    final PlaceSelection saved = await storage.read();
    expect(saved.governorateId, 'gov-24');
    expect(saved.unitId, 'gov-24-c-14');
    expect(saved.label, 'Qism Awwal Sohag');
  });

  test('choosing everywhere clears what was saved', () async {
    const PlaceStorage storage = PlaceStorage();
    await storage.write(PlaceSelection.all.withGovernorate(_sohag));
    await storage.write(PlaceSelection.all);
    final PlaceSelection saved = await storage.read();
    expect(saved.isEverywhere, isTrue);
    expect(saved.label, 'Everywhere');
  });

  test('the notifier keeps the choice in memory and on the device', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(selectedPlaceProvider);
    await _settle();

    await container
        .read(selectedPlaceProvider.notifier)
        .choose(PlaceSelection.all.withGovernorate(_sohag));
    expect(container.read(selectedPlaceProvider).governorateId, 'gov-24');

    final PlaceSelection stored = await const PlaceStorage().read();
    expect(stored.governorateName, 'Sohag');
  });
}
