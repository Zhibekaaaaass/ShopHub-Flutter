import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shophub/services/api_service.dart';

Map<String, dynamic> productJson(Object price) => {
      'id': 1,
      'title': 'Test shoe',
      'price': price,
      'description': 'A test product',
      'category': 'shoes',
      'image': 'https://example.com/shoe.png',
      'rating': {'rate': 4.5, 'count': 12},
    };

void main() {
  test('fetchProducts parses a successful response', () async {
    final service = ApiService(
      client: MockClient((_) async => http.Response(
            jsonEncode([productJson(42)]),
            200,
          )),
    );

    final products = await service.fetchProducts();

    expect(products, hasLength(1));
    expect(products.single.title, 'Test shoe');
    expect(products.single.price, 42.0);
    service.close();
  });

  test('fetchProducts reports non-200 status codes', () async {
    final service = ApiService(
      client: MockClient((_) async => http.Response('Unavailable', 503)),
    );

    await expectLater(
      service.fetchProducts(),
      throwsA(isA<ApiException>()),
    );
    service.close();
  });

  test('fetchProducts rejects malformed JSON', () async {
    final service = ApiService(
      client: MockClient((_) async => http.Response('{broken', 200)),
    );

    await expectLater(
      service.fetchProducts(),
      throwsA(isA<ApiException>()),
    );
    service.close();
  });

  test('fetchProducts rejects a non-list JSON response', () async {
    final service = ApiService(
      client: MockClient((_) async => http.Response('{"error":true}', 200)),
    );

    await expectLater(
      service.fetchProducts(),
      throwsA(isA<ApiException>()),
    );
    service.close();
  });
}
