import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/auth_controller.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/enums.dart';
import '../../theme/app_theme.dart';
import '../../utils/dialogs.dart';
import '../../widgets/common_widgets.dart';

/// Cadastro de nova conta (usuário comum ou técnico).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _sector = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  UserRole _role = UserRole.usuario;
  bool _obscure = true;

  @override
  void dispose() {
    for (final c in [_name, _email, _sector, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthController>();
    final ok = await auth.register(
      name: _name.text,
      email: _email.text,
      password: _password.text,
      role: _role,
      sector: _sector.text,
    );
    if (!mounted) return;
    if (ok) {
      showAppSnackBar(context, 'Conta criada! Bem-vindo(a), ${_name.text.trim()}.');
      // O AuthGate já trocou para a Home; remove esta tela da pilha.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      showAppSnackBar(context, auth.errorMessage ?? 'Erro ao criar conta.',
          error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthController>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 480,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text('Você é...', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<UserRole>(
                  segments: const [
                    ButtonSegment(
                      value: UserRole.usuario,
                      label: Text('Usuário'),
                      icon: Icon(Icons.person_outline),
                    ),
                    ButtonSegment(
                      value: UserRole.tecnico,
                      label: Text('Técnico de TI'),
                      icon: Icon(Icons.engineering_outlined),
                    ),
                  ],
                  selected: {_role},
                  onSelectionChanged: (s) => setState(() => _role = s.first),
                ),
                const SizedBox(height: 8),
                Text(
                  _role == UserRole.usuario
                      ? 'Abre chamados e acompanha o atendimento.'
                      : 'Vê todos os chamados e altera o status.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: AppDecorations.input('Nome completo', Icons.badge_outlined),
                  validator: (v) => Validators.minLength(v, 3, field: 'Nome'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: AppDecorations.input('E-mail', Icons.email_outlined),
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _sector,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: AppDecorations.input(
                    'Setor (opcional)',
                    Icons.apartment,
                    hint: 'Ex.: Financeiro - 2º andar',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.next,
                  decoration: AppDecorations.input('Senha', Icons.lock_outline)
                      .copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: Validators.password,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirm,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration:
                      AppDecorations.input('Confirmar senha', Icons.lock_reset),
                  validator: (v) =>
                      v != _password.text ? 'As senhas não conferem' : null,
                ),
                const SizedBox(height: 28),
                LoadingButton(
                  label: 'Criar conta',
                  icon: Icons.person_add_alt_1,
                  isLoading: isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
