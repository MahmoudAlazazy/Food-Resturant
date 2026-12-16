import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/place_address.dart';

/// Turns a point on the map into a street and a city.
///
/// OpenStreetMap's own geocoder, so the app never needs a paid maps key. Their
/// usage policy asks for an identifying User-Agent and no more than one call a
/// second, which is why the screen only asks when the pin comes to rest.
class NominatimGeocoding {
  NominatimGeocoding({http.Client? client}) : _client = client ?? http.Client();

  static const String _host = 'https://nominatim.openstreetmap.org/reverse';
  static const Duration _timeout = Duration(seconds: 8);

  final http.Client _client;

  Future<PlaceAddress> reverse({required double lat, required double lng}) async {
    final Uri uri = Uri.parse(
      '$_host?format=jsonv2&zoom=18&addressdetails=1&lat=$lat&lon=$lng',
    );
    try {
      final http.Response response = await _client
          .get(uri, headers: <String, String>{
            'accept': 'application/json',
            'user-agent': 'MadarFood/1.0 (food delivery demo app)',
            // The app's interface is English, so ask for the English names
            // instead of the bilingual string OpenStreetMap keeps.
            'accept-language': 'en',
          })
          .timeout(_timeout);
      if (response.statusCode >= 400) {
        return const PlaceAddress();
      }
      final Object? decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const PlaceAddress();
      }
      return _place(decoded);
    } catch (_) {
      return const PlaceAddress();
    }
  }

  PlaceAddress _place(Map<String, dynamic> json) {
    final Map<String, dynamic> parts =
        (json['address'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final String city = (parts['city'] ??
            parts['town'] ??
            parts['village'] ??
            parts['state'] ??
            '')
        .toString();
    return PlaceAddress(
      street: _english(_street(parts)),
      city: _english(city),
      display: _english(
        (json['display_name'] as String? ?? '').split(',').first.trim(),
      ),
    );
  }

  static final RegExp _otherScript = RegExp(r'[\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF]');

  /// OpenStreetMap keeps a road's name as one string that can carry both the
  /// Latin and the Arabic spelling. The app's interface is English, so only the
  /// Latin part is kept; a name with no Latin part at all is left as it is.
  String _english(String value) {
    if (!_otherScript.hasMatch(value)) {
      return value;
    }
    final String latin = value
        .replaceAll(_otherScript, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return latin.isEmpty ? value : latin;
  }

  /// Nominatim puts the street under one of several keys depending on the place.
  String _street(Map<String, dynamic> parts) {
    final String road =
        (parts['road'] ?? parts['pedestrian'] ?? parts['footway'] ?? '')
            .toString();
    final String number = (parts['house_number'] ?? '').toString();
    if (road.isEmpty) {
      return (parts['suburb'] ?? parts['neighbourhood'] ?? '').toString();
    }
    return number.isEmpty ? road : '$number $road';
  }
}
