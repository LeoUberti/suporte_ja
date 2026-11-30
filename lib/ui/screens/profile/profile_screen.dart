import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/auth_controller.dart';
import '../../../controllers/theme_controller.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/app_user.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../utils/dialogs.dart';
import '../../widgets/common_widgets.dart';

/// Aba "Perfil": dados do usuário, edição, tema escuro e sair.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editProfile(BuildContext context, AppUser user) async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => _EditProfileDialog(user: user),
    );
    if (result == null || !context.mounted) return;

    final auth = context.read<AuthController>();
    final ok = await auth.updateProfile(name: result.$1, sector: result.$2);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      ok ? 'Perfil atualizado!' : auth.errorMessage ?? 'Erro ao salvar.',
      error: !ok,
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Sair',
      message: 'Deseja realmente sair da sua conta?',
      confirmLabel: 'Sair',
    );
    if (!confirmed || !context.mounted) return;
    await context.read<AuthController>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final theme = context.watch<ThemeController>();
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    if (user == null) return const SizedBox.shrink();

    return ResponsiveCenter(
      maxWidth: 560,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(
            child: CircleAvatar(
              radius: 44,
              child: Text(user.initials, style: textTheme.headlineMedium),
            ),
          ),
          const SizedBox(height: 12),
          Text(user.name, textAlign: TextAlign.center, style: textTheme.titleLarge),
          Text(user.email, textAlign: TextAlign.center, style: textTheme.bodyMedium),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: Icon(
                user.isTecnico ? Icons.engineering : Icons.person,
                size: 18,
              ),
              label: Text(user.role.label),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Nome'),
                  subtitle: Text(user.name),
                ),
                ListTile(
                  leading: const Icon(Icons.apartment),
                  title: const Text('Setor'),
                  subtitle: Text(user.sector.isEmpty ? 'Não informado' : user.sector),
                ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Editar perfil'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editProfile(context, user),
                ),
              ],
            ),
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Tema escuro'),
                  subtitle: const Text('Fica salvo no aparelho'),
                  value: theme.isDark,
                  onChanged: theme.setDark,
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Sobre o app'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.about),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => _signOut(context),
            icon: const Icon(Icons.logout),
            label: const Text('Sair da conta'),
          ),
        ],
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.user});

  final AppUser user;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.name);
  late final _sector = TextEditingController(text: widget.user.sector);

  @override
  void dispose() {
    _name.dispose();
    _sector.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar perfil'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: AppDecorations.input('Nome', Icons.badge_outlined),
              validator: (v) => Validators.minLength(v, 3, field: 'Nome'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _sector,
              decoration: AppDecorations.input('Setor', Icons.apartment),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, (_name.text, _sector.text));
            }
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
