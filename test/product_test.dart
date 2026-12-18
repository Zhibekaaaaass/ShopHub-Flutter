import 'package:flutter_test/flutter_test.dart';
import 'package:shophub/models/product.dart';

void main() {
  Map<String, dynamic> json(Object price) => {
        'id': 1,
        'title': 'Test',
        'price': price,
        'description': 'd',
        'category': 'c',
        'image': 'https://example.com/a.png',
        'rating': {'rate': 4, 'count': 120},
      };

  test('fromJson accepts integer price (server sends 109 not 109.0)', () {
    expect(Product.fromJson(json(109)).price, 109.0);
  });

  test('fromJson accepts double price', () {
    expect(Product.fromJson(json(109.95)).price, 109.95);
  });

  test('toJson -> fromJson round trip keeps data', () {
    final p = Product.fromJson(json(10));
    final copy = Product.fromJson(p.toJson());
    expect(copy.id, p.id);
    expect(copy.price, p.price);
    expect(copy.ratingCount, 120);
  });
}
