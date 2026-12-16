import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madar_food/features/addresses/data/datasources/nominatim_geocoding.dart';
import 'package:madar_food/features/addresses/domain/entities/place_address.dart';

void main() {
  test('asks OpenStreetMap for English names and reads the street', () async {
    late http.Request seen;
    final NominatimGeocoding geocoding = NominatimGeocoding(
      client: MockClient((http.Request request) async {
        seen = request;
        return http.Response(
          jsonEncode(<String, Object>{
            'display_name': 'Rue Larbi Tebessi, Alger, Algérie',
            'address': <String, Object>{
              'road': 'Rue Larbi Tebessi',
              'city': 'Algiers',
            },
          }),
          200,
        );
      }),
    );

    final PlaceAddress place = await geocoding.reverse(lat: 36.75, lng: 3.06);

    expect(seen.headers['accept-language'], 'en');
    expect(place.street, 'Rue Larbi Tebessi');
    expect(place.city, 'Algiers');
    expect(place.display, 'Rue Larbi Tebessi');
  });

  test('a road named in two scripts keeps only the English spelling', () async {
    final NominatimGeocoding geocoding = NominatimGeocoding(
      client: MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(
            jsonEncode(<String, Object>{
              'display_name': 'Rue Larbi Tebessi شارع العربي التبسي, Alger',
              'address': <String, Object>{
                'road': 'Rue Larbi Tebessi شارع العربي التبسي',
                'city': 'Algiers',
              },
            }),
          ),
          200,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
          },
        ),
      ),
    );

    final PlaceAddress place = await geocoding.reverse(lat: 36.75, lng: 3.06);

    expect(place.street, 'Rue Larbi Tebessi');
    expect(place.display, 'Rue Larbi Tebessi');
    expect(place.city, 'Algiers');
  });

  test('a failed lookup leaves the fields empty instead of throwing', () async {
    final NominatimGeocoding geocoding = NominatimGeocoding(
      client: MockClient((_) async => http.Response('down', 503)),
    );

    final PlaceAddress place = await geocoding.reverse(lat: 0, lng: 0);

    expect(place.isEmpty, isTrue);
  });
}
