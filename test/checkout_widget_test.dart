import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shophub/models/product.dart';
import 'package:shophub/providers/cart_provider.dart';
import 'package:shophub/screens/checkout_screen.dart';
import 'package:shophub/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('checkout displays customer form and live order summary',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cart = CartProvider(StorageService(prefs));
    cart.add(const Product(
      id: 1,
      title: 'Classic Sneaker',
      price: 59.50,
      description: 'A comfortable sneaker.',
      category: 'shoes',
      image: 'https://example.com/sneaker.png',
      rating: 4.4,
      ratingCount: 30,
    ));
    await cart.flushPersistence();

    await tester.pumpWidget(
      ChangeNotifierProvider<CartProvider>.value(
        value: cart,
        child: const MaterialApp(home: CheckoutScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contact information'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Delivery information'), findsOneWidget);
    expect(find.text('Order summary'), findsOneWidget);
    expect(find.text('Classic Sneaker  ×  1'), findsOneWidget);
    expect(find.text('\$59.50'), findsWidgets);
    expect(find.textContaining('Place demo order'), findsOneWidget);
  });
}
