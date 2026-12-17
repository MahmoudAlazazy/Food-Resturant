import '../../../../core/network/api_client.dart';
import '../../domain/entities/place.dart';
import '../../domain/repositories/locations_repository.dart';

/// Reads the location tree from `GET /locations`.
class ApiLocationsRepository implements LocationsRepository {
  const ApiLocationsRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Governorate>> tree() async {
    final Map<String, dynamic> json = await _client.get('/user/locations');
    final Object? items = json['items'];
    if (items is! List) {
      return const <Governorate>[];
    }
    return items.whereType<Map<String, dynamic>>().map(_governorate).toList();
  }

  Governorate _governorate(Map<String, dynamic> json) {
    final List<dynamic> units = json['centers'] as List<dynamic>? ?? <dynamic>[];
    return Governorate(
      id: json['id'] as String? ?? '',
      nameAr: json['nameAr'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      needsReview: json['needsReview'] as bool? ?? false,
      units: units
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> unit) => PlaceUnit(
              id: unit['id'] as String? ?? '',
              governorateId: unit['governorateId'] as String? ?? '',
              nameAr: unit['nameAr'] as String? ?? '',
              nameEn: unit['nameEn'] as String? ?? '',
              type: PlaceUnitType.fromApi(unit['unitType']),
            ),
          )
          .toList(),
    );
  }
}
