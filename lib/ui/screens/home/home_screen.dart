import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/dialogs.dart';
import '../../widgets/app_drawer.dart';
import '../dashboard/dashboard_screen.dart';
import '../profile/profile_screen.dart';
import '../tickets/ticket_list_screen.dart';

/// Tela principal com 3 abas.
///
/// Layout responsivo: em celular usa BottomNavigationBar; em telas
/// largas (tablet / paisagem) troca por NavigationRail na lateral.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _titles = ['Chamados', 'Visão geral', 'Meu perfil'];
  static const _destinations = [
    (Icons.list_alt_outlined, Icons.list_alt, 'Chamados'),
    (Icons.insights_outlined, Icons.insights, 'Visão geral'),
    (Icons.person_outline, Icons.person, 'Perfil'),
  ];

  void _selectTab(int index) => setState(() => _index = index);

  Future<void> _signOut() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Sair',
      message: 'Deseja realmente sair da sua conta?',
      confirmLabel: 'Sair',
    );
    if (!confirmed || !mounted) return;
    await context.read<AuthController>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final body = IndexedStack(
      index: _index,
      children: const [
        TicketListScreen(),
        DashboardScreen(),
        ProfileScreen(),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 840;
        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_index]),
            actions: [
              if (user != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Chip(
                    avatar: Icon(
                      user.isTecnico ? Icons.engineering : Icons.person,
                      size: 18,
                    ),
                    label: Text(user.role.label),
                  ),
                ),
            ],
          ),
          drawer: AppDrawer(
            currentIndex: _index,
            onSelectTab: _selectTab,
            onSignOut: _signOut,
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _index,
                      onDestinationSelected: _selectTab,
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final d in _destinations)
                          NavigationRailDestination(
                            icon: Icon(d.$1),
                            selectedIcon: Icon(d.$2),
                            label: Text(d.$3),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: body),
                  ],
                )
              : body,
          floatingActionButton: _index == 0
              ? FloatingActionButton.extended(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.newTicket),
                  icon: const Icon(Icons.add),
                  label: const Text('Novo chamado'),
                )
              : null,
          bottomNavigationBar: wide
              ? null
              : BottomNavigationBar(
                  currentIndex: _index,
                  onTap: _selectTab,
                  items: [
                    for (final d in _destinations)
                      BottomNavigationBarItem(
                        icon: Icon(d.$1),
                        activeIcon: Icon(d.$2),
                        label: d.$3,
                      ),
                  ],
                ),
        );
      },
    );
  }
}
