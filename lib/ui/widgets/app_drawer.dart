import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_controller.dart';
import '../routes/app_routes.dart';

/// Menu lateral do app.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onSignOut,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final scheme = Theme.of(context).colorScheme;

    Widget tab(IconData icon, String label, int index) => ListTile(
          leading: Icon(icon),
          title: Text(label),
          selected: currentIndex == index,
          onTap: () {
            Navigator.pop(context);
            onSelectTab(index);
          },
        );

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: scheme.primary),
            accountName: Text(user?.name ?? ''),
            accountEmail: Text(
              '${user?.email ?? ''}  •  ${user?.role.label ?? ''}',
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: scheme.onPrimary,
              child: Text(
                user?.initials ?? '?',
                style: TextStyle(fontSize: 22, color: scheme.primary),
              ),
            ),
          ),
          tab(Icons.list_alt, 'Chamados', 0),
          tab(Icons.insights, 'Visão geral', 1),
          tab(Icons.person_outline, 'Meu perfil', 2),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Sobre o app'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.about);
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sair'),
            onTap: () {
              Navigator.pop(context);
              onSignOut();
            },
          ),
        ],
      ),
    );
  }
}
