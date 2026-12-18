import 'package:flutter_test/flutter_test.dart';
import 'package:shophub/utils/deep_link.dart';

void main() {
  test('parses a custom scheme product deep link', () {
    expect(productIdFromRoute('narxoz://store/product/5'), 5);
  });

  test('parses an app route product link', () {
    expect(productIdFromRoute('/product/12'), 12);
  });

  test('returns null for invalid or unrelated routes', () {
    expect(productIdFromRoute('/cart'), isNull);
    expect(productIdFromRoute('narxoz://store/product/not-a-number'), isNull);
  });
}
