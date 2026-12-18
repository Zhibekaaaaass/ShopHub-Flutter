import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

enum LoadStatus { loading, success, error }

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._api, this._storage);

  final ApiService _api;
  final StorageService _storage;

  LoadStatus _status = LoadStatus.loading;
  List<Product> _products = [];
  String _error = '';
  bool _isOffline = false;
  String _query = '';
  String? _category;

  LoadStatus get status => _status;
  String get error => _error;
  bool get isOffline => _isOffline;
  String? get category => _category;
  List<Product> get allProducts => List.unmodifiable(_products);

  List<String> get categories =>
      (_products.map((p) => p.category).toSet().toList())..sort();

  List<Product> get visibleProducts {
    final q = _query.trim().toLowerCase();
    return _products.where((p) {
      final matchCategory = _category == null || p.category == _category;
      final matchQuery = q.isEmpty || p.title.toLowerCase().contains(q);
      return matchCategory && matchQuery;
    }).toList();
  }

  Product? findById(int id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Loading -> Success, or Loading -> Error (with Retry).
  /// If the network fails but an offline cache exists, the cached data is
  /// shown with an "offline" banner instead of a blocking error.
  Future<void> loadProducts({bool showSpinner = true}) async {
    if (showSpinner) {
      _status = LoadStatus.loading;
      notifyListeners();
    }
    try {
      _products = await _api.fetchProducts();
      _error = '';
      _isOffline = false;
      _status = LoadStatus.success;
      await _storage.saveProductsCache(_products);
    } on ApiException catch (e) {
      final cached = _storage.loadProductsCache();
      if (cached != null && cached.isNotEmpty) {
        _products = cached;
        _error = '';
        _isOffline = true;
        _status = LoadStatus.success;
      } else {
        _error = e.message;
        _status = LoadStatus.error;
      }
    }
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setCategory(String? value) {
    _category = value;
    notifyListeners();
  }

  Future<void> clearCache() => _storage.clearProductsCache();
}
