import 'package:flutter/material.dart';

/// Tema Material 3 do app (claro e escuro) gerado a partir de uma cor base.
class AppTheme {
  AppTheme._();

  static const seedColor = Color(0xFF0B6E4F);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}

/// Decorações padrão dos campos de formulário.
class AppDecorations {
  AppDecorations._();

  static InputDecoration input(String label, IconData icon, {String? hint}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );
}
