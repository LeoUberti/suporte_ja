import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistência local com SharedPreferences: tema escolhido e último
/// e-mail usado no login.
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _themeKey = 'theme_mode';
  static const _lastEmailKey = 'last_email';

  ThemeMode get themeMode {
    final saved = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.light,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);

  String get lastEmail => _prefs.getString(_lastEmailKey) ?? '';

  Future<void> setLastEmail(String email) =>
      _prefs.setString(_lastEmailKey, email);
}
