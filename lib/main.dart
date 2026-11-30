import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'firebase_options.dart';

/// Ponto de entrada do app.
///
/// Inicializa o Firebase, a formatação de datas em português e o
/// SharedPreferences antes de desenhar a primeira tela.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initializeDateFormatting('pt_BR');
  final prefs = await SharedPreferences.getInstance();

  runApp(SuporteJaApp(prefs: prefs));
}
