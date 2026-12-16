/// What an administrative unit under a governorate is: a markaz, one of a
/// city's police districts (qism), or a city in governorates not divided into
/// markaz.
enum PlaceUnitType {
  markaz,
  qism,
  city;

  static PlaceUnitType fromApi(Object? value) {
    return switch (value) {
      'qism' => PlaceUnitType.qism,
      'city' => PlaceUnitType.city,
      _ => PlaceUnitType.markaz,
    };
  }

  String get label => switch (this) {
    PlaceUnitType.markaz => 'Markaz',
    PlaceUnitType.qism => 'Districts',
    PlaceUnitType.city => 'Cities',
  };
}

class PlaceUnit {
  const PlaceUnit({
    required this.id,
    required this.governorateId,
    required this.name,
    required this.type,
  });

  final String id;
  final String governorateId;
  final String name;
  final PlaceUnitType type;
}

class Governorate {
  const Governorate({
    required this.id,
    required this.name,
    required this.units,
    this.needsReview = false,
  });

  final String id;
  final String name;
  final List<PlaceUnit> units;
  final bool needsReview;

  List<PlaceUnit> unitsOf(PlaceUnitType type) =>
      units.where((PlaceUnit unit) => unit.type == type).toList();

  /// The types this governorate actually has, in display order.
  List<PlaceUnitType> get presentTypes => PlaceUnitType.values
      .where((PlaceUnitType type) => unitsOf(type).isNotEmpty)
      .toList();
}

/// The area the shopper picked. A governorate on its own means the whole
/// governorate; adding a unit narrows it to that unit.
class PlaceSelection {
  const PlaceSelection({
    this.governorateId,
    this.governorateName,
    this.unitId,
    this.unitName,
  });

  static const PlaceSelection all = PlaceSelection();

  final String? governorateId;
  final String? governorateName;
  final String? unitId;
  final String? unitName;

  bool get isEverywhere => governorateId == null;

  /// What the home header shows under "Deliver to".
  String get label {
    if (governorateId == null) {
      return 'Everywhere';
    }
    return unitName ?? governorateName ?? '';
  }

  PlaceSelection withGovernorate(Governorate governorate) => PlaceSelection(
    governorateId: governorate.id,
    governorateName: governorate.name,
  );

  PlaceSelection withUnit(PlaceUnit unit) => PlaceSelection(
    governorateId: governorateId,
    governorateName: governorateName,
    unitId: unit.id,
    unitName: unit.name,
  );
}
