import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madar_pos/features/pos/data/pos_http.dart';
import 'package:madar_pos/features/pos/data/remote_catalog.dart';
import 'package:madar_pos/features/pos/domain/catalog.dart';

class _Session implements AdminSession {
  String? value =
      '{"token":"test-token","account":{"id":"restaurant-1","email":"kitchen@test.local","restaurantName":"Test Kitchen"}}';
  @override
  String? read() => value;
  @override
  bool remembered = true;
  @override
  void write(String? next, {bool remember = true}) {
    value = next;
    remembered = remember;
  }
}

void main() {
  test('new product sends the discount as the selling price', () async {
    late Map<String, dynamic> body;
    final client = MockClient((request) async {
      body = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response('{"data":{}}', 201);
    });
    final repo = RemoteCatalog(PosHttp(client, 'https://api.test/api'), _Session());
    await repo.save(
      const ProductDraft(
        id: 'veg-burger',
        name: 'Vegetable Burger',
        categoryId: 'cat-burger',
        restaurantId: 'pizza-31',
        price: 220,
        description: '',
        image: '',
        active: true,
        oldPrice: 250,
      ),
      editing: false,
    );
    expect(body['priceEgp'], 220);
    expect(body['oldPriceEgp'], 250);
    expect(body['id'], 'veg-burger');
  });

  test('clearing the discount clears the stored old price', () async {
    late Map<String, dynamic> body;
    final client = MockClient((request) async {
      body = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response('{"data":{}}', 200);
    });
    final repo = RemoteCatalog(PosHttp(client, 'https://api.test/api'), _Session());
    await repo.save(
      const ProductDraft(
        id: 'veg-burger',
        name: 'Vegetable Burger',
        categoryId: 'cat-burger',
        restaurantId: 'pizza-31',
        price: 250,
        description: '',
        image: '',
        active: true,
      ),
      editing: true,
    );
    expect(body['priceEgp'], 250);
    expect(body.containsKey('oldPriceEgp'), isTrue);
    expect(body['oldPriceEgp'], isNull);
  });
}
