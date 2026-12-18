import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shophub/models/product.dart';
import 'package:shophub/providers/product_provider.dart';
import 'package:shophub/services/api_service.dart';
import 'package:shophub/services/storage_service.dart';

Map<String, dynamic> productJson() => {
      'id': 2,
      'title': 'Cached sneaker',
      'price': 75,
      'description': 'Cached product',
      'category': 'shoes',
      'image': 'https://example.com/cached.png',
      'rating': {'rate': 4.2, 'count': 8},
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('provider moves from loading to success and caches products', () async {
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    final api = ApiService(
      client: MockClient((_) async => http.Response(
            jsonEncode([productJson()]),
            200,
          )),
    );
    final provider = ProductProvider(api, storage);

    await provider.loadProducts();

    expect(provider.status, LoadStatus.success);
    expect(provider.allProducts.single.title, 'Cached sneaker');
    expect(storage.loadProductsCache(), hasLength(1));
    api.close();
  });

  test('provider uses cached products when the network is unavailable',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    await storage.saveProductsCache([Product.fromJson(productJson())]);

    final api = ApiService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    final provider = ProductProvider(api, storage);

    await provider.loadProducts();

    expect(provider.status, LoadStatus.success);
    expect(provider.isOffline, isTrue);
    expect(provider.allProducts.single.title, 'Cached sneaker');
    api.close();
  });

  test('provider exposes error state when there is no offline cache',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final api = ApiService(
      client: MockClient((_) async => http.Response('Unavailable', 503)),
    );
    final provider = ProductProvider(api, StorageService(prefs));

    await provider.loadProducts();

    expect(provider.status, LoadStatus.error);
    expect(provider.error, isNotEmpty);
    api.close();
  });
}
