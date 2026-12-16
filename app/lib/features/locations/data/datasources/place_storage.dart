import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/place.dart';

/// Remembers the picked area on the device, so a reload opens the same one.
class PlaceStorage {
  const PlaceStorage();

  static const String _governorateId = 'place_governorate_id';
  static const String _governorateName = 'place_governorate_name';
  static const String _unitId = 'place_unit_id';
  static const String _unitName = 'place_unit_name';

  Future<PlaceSelection> read() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? governorateId = prefs.getString(_governorateId);
    if (governorateId == null) {
      return PlaceSelection.all;
    }
    return PlaceSelection(
      governorateId: governorateId,
      governorateName: prefs.getString(_governorateName),
      unitId: prefs.getString(_unitId),
      unitName: prefs.getString(_unitName),
    );
  }

  Future<void> write(PlaceSelection place) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (place.governorateId == null) {
      await prefs.remove(_governorateId);
      await prefs.remove(_governorateName);
      await prefs.remove(_unitId);
      await prefs.remove(_unitName);
      return;
    }
    await prefs.setString(_governorateId, place.governorateId!);
    await prefs.setString(_governorateName, place.governorateName ?? '');
    if (place.unitId == null) {
      await prefs.remove(_unitId);
      await prefs.remove(_unitName);
    } else {
      await prefs.setString(_unitId, place.unitId!);
      await prefs.setString(_unitName, place.unitName ?? '');
    }
  }
}
