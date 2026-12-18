import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Disk persistence (SharedPreferences + jsonEncode/jsonDecode).
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String themeKey = 'app_theme_dark_mode';
  static const String cartKey = 'cart_items';
  static const String productsCacheKey = 'products_cache';

  // ---- theme ----
  bool get isDarkMode => _prefs.getBool(themeKey) ?? false;
  Future<void> setDarkMode(bool value) => _prefs.setBool(themeKey, value);

  // ---- cart ----
  List<CartItem> loadCart() {
    final raw = _prefs.getString(cartKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // corrupted data must never crash the app on cold start
    }
  }

  Future<void> saveCart(List<CartItem> items) => _prefs.setString(
        cartKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );

  // ---- offline products cache ----
  List<Product>? loadProductsCache() {
    final raw = _prefs.getString(productsCacheKey);
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProductsCache(List<Product> products) => _prefs.setString(
        productsCacheKey,
        jsonEncode(products.map((e) => e.toJson()).toList()),
      );

  Future<void> clearProductsCache() => _prefs.remove(productsCacheKey);
}

/// Encrypted storage (iOS Keychain / Android Keystore) - bonus feature.
class SecureStorageService {
  const SecureStorageService();

  static const String _nameKey = 'display_name';
  static const String _emailKey = 'checkout_email';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<String?> readName() async {
    try {
      return await _storage.read(key: _nameKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeName(String value) =>
      _storage.write(key: _nameKey, value: value);

  Future<String?> readEmail() async {
    try {
      return await _storage.read(key: _emailKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeEmail(String value) =>
      _storage.write(key: _emailKey, value: value);

  Future<void> deleteEmail() async {
    try {
      await _storage.delete(key: _emailKey);
    } catch (_) {
      // Secure storage may be unavailable in a test or unsupported runtime.
    }
  }
}
