import 'package:flutter/material.dart';

import '../data/services/preferences_service.dart';

/// Tema claro/escuro, salvo localmente com SharedPreferences.
class ThemeController extends ChangeNotifier {
  ThemeController(PreferencesService prefs)
      : _prefs = prefs,
        _mode = prefs.themeMode;

  final PreferencesService _prefs;
  ThemeMode _mode;

  ThemeMode get themeMode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> setDark(bool value) async {
    _mode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _prefs.setThemeMode(_mode);
  }
}
