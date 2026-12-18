import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/product.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/product_by_id_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/settings_screen.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'utils/app_theme.dart';
import 'utils/deep_link.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load persisted data BEFORE runApp(): theme and cart are restored
  // synchronously by the providers, so the first frame is already correct.
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
        ChangeNotifierProvider(create: (_) => CartProvider(storage)),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(ApiService(), storage)..loadProducts(),
        ),
      ],
      child: const ShopHubApp(),
    ),
  );
}

class ShopHubApp extends StatelessWidget {
  const ShopHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp(
      title: 'ShopHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      onGenerateInitialRoutes: _initialRoutes,
      onGenerateRoute: _onGenerateRoute,
    );
  }
}

MaterialPageRoute<void> _page(Widget child, RouteSettings settings) =>
    MaterialPageRoute<void>(builder: (_) => child, settings: settings);

/// Cold start. A deep link like narxoz://store/product/5 opens
/// Catalog -> Product 5 (so Back goes to the catalog).
List<Route<dynamic>> _initialRoutes(String initialRoute) {
  const home = RouteSettings(name: '/');
  final id = productIdFromRoute(initialRoute);
  return [
    _page(const CatalogScreen(), home),
    if (id != null)
      _page(ProductByIdScreen(productId: id),
          RouteSettings(name: '/product/$id')),
  ];
}

Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
  final name = settings.name ?? '/';
  switch (name) {
    case '/':
      return _page(const CatalogScreen(), settings);
    case '/cart':
      return _page(const CartScreen(), settings);
    case '/settings':
      return _page(const SettingsScreen(), settings);
    case '/checkout':
      return _page(const CheckoutScreen(), settings);
    case '/order-success':
      final order = settings.arguments;
      if (order is Map<String, dynamic>) {
        return _page(OrderSuccessScreen(order: order), settings);
      }
    case '/product':
      final arg = settings.arguments;
      if (arg is Product) {
        return _page(ProductDetailScreen(product: arg), settings);
      }
  }
  // Warm-start deep link
  final id = productIdFromRoute(name);
  if (id != null) return _page(ProductByIdScreen(productId: id), settings);
  return _page(const CatalogScreen(), settings);
}
