import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shophub/models/product.dart';
import 'package:shophub/providers/cart_provider.dart';
import 'package:shophub/services/storage_service.dart';

Product sampleProduct() => const Product(
      id: 7,
      title: 'Test sneaker',
      price: 89.99,
      description: 'Test description',
      category: 'shoes',
      image: 'https://example.com/shoe.png',
      rating: 4.5,
      ratingCount: 20,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('add, increment, decrement and remove update totals', () async {
    final prefs = await SharedPreferences.getInstance();
    final cart = CartProvider(StorageService(prefs));

    cart.add(sampleProduct());
    cart.add(sampleProduct());
    expect(cart.totalCount, 2);
    expect(cart.totalPrice, closeTo(179.98, 0.00001));

    cart.decrement(7);
    expect(cart.totalCount, 1);
    expect(cart.totalPrice, 89.99);

    cart.remove(7);
    expect(cart.isEmpty, isTrue);
    expect(cart.totalPrice, 0);
    await cart.flushPersistence();
  });

  test('cart is restored from SharedPreferences after recreation', () async {
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    final firstCart = CartProvider(storage);

    firstCart.add(sampleProduct());
    await firstCart.flushPersistence();

    final restoredCart = CartProvider(storage);
    expect(restoredCart.totalCount, 1);
    expect(restoredCart.items.single.product.title, 'Test sneaker');
  });

  test('clear persists an empty cart', () async {
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    final cart = CartProvider(storage);

    cart.add(sampleProduct());
    await cart.flushPersistence();
    cart.clear();
    await cart.flushPersistence();

    expect(storage.loadCart(), isEmpty);
  });
}
