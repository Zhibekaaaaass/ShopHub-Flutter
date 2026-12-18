import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

/// Single global cart store. Every screen (catalog, detail, cart, badge)
/// reads from this one object, so they are always in sync.
class CartProvider extends ChangeNotifier {
  CartProvider(StorageService storage)
      : _storage = storage,
        _items = storage.loadCart(); // restored from disk on cold start

  final StorageService _storage;
  final List<CartItem> _items;
  Future<void> _saveQueue = Future<void>.value();
  String? _persistenceError;

  String? get persistenceError => _persistenceError;

  /// Wait until the latest queued cart write has finished.
  Future<void> flushPersistence() => _saveQueue;

  /// Read-only view: UI cannot mutate the list without notifyListeners().
  UnmodifiableListView<CartItem> get items => UnmodifiableListView(_items);

  bool get isEmpty => _items.isEmpty;
  int get totalCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  int quantityOf(int productId) {
    for (final item in _items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }

  void add(Product product) {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index == -1) {
      _items.add(CartItem(product: product));
    } else {
      _items[index].quantity++;
    }
    _commit();
  }

  void decrement(int productId) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index == -1) return;
    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }
    _commit();
  }

  void remove(int productId) {
    _items.removeWhere((i) => i.product.id == productId);
    _commit();
  }

  void clear() {
    _items.clear();
    _commit();
  }

  void _commit() {
    notifyListeners();
    // Queue writes so rapid +/- taps cannot finish out of order and restore
    // an older cart snapshot after a newer one.
    _saveQueue = _saveQueue.then((_) async {
      try {
        await _storage.saveCart(_items);
        _persistenceError = null;
      } catch (error) {
        _persistenceError = error.toString();
      }
    });
  }
}
