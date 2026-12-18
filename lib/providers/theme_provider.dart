import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  // The saved value is read synchronously from an already-loaded
  // SharedPreferences instance (see main()), so the very first frame
  // already uses the right theme - no flash of the wrong theme.
  ThemeProvider(StorageService storage)
      : _storage = storage,
        _isDark = storage.isDarkMode;

  final StorageService _storage;
  bool _isDark;

  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDark(bool value) async {
    if (value == _isDark) return;
    _isDark = value;
    notifyListeners();
    await _storage.setDarkMode(value);
  }
}
