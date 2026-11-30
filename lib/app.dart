import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/auth_controller.dart';
import 'controllers/theme_controller.dart';
import 'controllers/ticket_controller.dart';
import 'core/constants/app_constants.dart';
import 'data/repositories/ticket_repository.dart';
import 'data/repositories/user_repository.dart';
import 'data/services/auth_service.dart';
import 'data/services/camera_service.dart';
import 'data/services/location_service.dart';
import 'data/services/preferences_service.dart';
import 'data/services/share_service.dart';
import 'ui/routes/app_routes.dart';
import 'ui/screens/auth/auth_gate.dart';
import 'ui/theme/app_theme.dart';

/// Widget raiz. Aqui é feita a injeção de dependências com o Provider:
/// serviços e repositórios (camada de dados) e os controllers
/// (camada de estado) ficam disponíveis para toda a árvore de widgets.
class SuporteJaApp extends StatelessWidget {
  const SuporteJaApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ---------- Camada de dados ----------
        Provider<PreferencesService>(create: (_) => PreferencesService(prefs)),
        Provider<AuthService>(create: (_) => AuthService(FirebaseAuth.instance)),
        Provider<UserRepository>(
          create: (_) => UserRepository(FirebaseFirestore.instance),
        ),
        Provider<TicketRepository>(
          create: (_) => TicketRepository(FirebaseFirestore.instance),
        ),
        Provider<CameraService>(create: (_) => CameraService()),
        Provider<LocationService>(create: (_) => LocationService()),
        Provider<ShareService>(create: (_) => ShareService()),

        // ---------- Camada de estado (controllers) ----------
        ChangeNotifierProvider<ThemeController>(
          create: (ctx) => ThemeController(ctx.read<PreferencesService>()),
        ),
        ChangeNotifierProvider<AuthController>(
          create: (ctx) => AuthController(
            ctx.read<AuthService>(),
            ctx.read<UserRepository>(),
            ctx.read<PreferencesService>(),
          ),
        ),
        // O TicketController depende do usuário logado: sempre que o
        // AuthController muda, o usuário é repassado para ele.
        ChangeNotifierProxyProvider<AuthController, TicketController>(
          create: (ctx) => TicketController(ctx.read<TicketRepository>()),
          update: (_, auth, tickets) => tickets!..bindUser(auth.user),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) => MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.themeMode,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const AuthGate(),
        ),
      ),
    );
  }
}
