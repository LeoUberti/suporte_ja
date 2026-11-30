import 'package:flutter/material.dart';

import '../screens/about/about_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/tickets/new_ticket_screen.dart';
import '../screens/tickets/ticket_detail_screen.dart';

/// Nomes das rotas nomeadas do app.
class AppRoutes {
  AppRoutes._();

  static const register = '/register';
  static const newTicket = '/tickets/new';
  static const ticketDetail = '/tickets/detail';
  static const about = '/about';
}

/// Gera as rotas. A tela inicial (login ou home) é decidida pelo AuthGate.
class AppRouter {
  AppRouter._();

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.register:
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case AppRoutes.newTicket:
        return MaterialPageRoute(
          builder: (_) => const NewTicketScreen(),
          settings: settings,
        );
      case AppRoutes.ticketDetail:
        final ticketId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => TicketDetailScreen(ticketId: ticketId),
          settings: settings,
        );
      case AppRoutes.about:
        return MaterialPageRoute(
          builder: (_) => const AboutScreen(),
          settings: settings,
        );
    }
    return null;
  }
}
