import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/common_widgets.dart';

/// Informações sobre o app e as bibliotecas utilizadas (referências).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _libraries = [
    ('Firebase Auth', 'Login com e-mail e senha'),
    ('Cloud Firestore', 'Banco de dados em tempo real'),
    ('Provider', 'Gerenciamento de estado'),
    ('SharedPreferences', 'Preferências locais (tema, último e-mail)'),
    ('image_picker', 'Câmera e galeria'),
    ('geolocator', 'Localização por GPS'),
    ('flutter_map + OpenStreetMap', 'Mapa do local do chamado'),
    ('share_plus', 'Compartilhamento nativo'),
    ('intl', 'Datas em português'),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre')),
      body: ResponsiveCenter(
        maxWidth: 560,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Center(child: AppLogo(size: 88)),
            const SizedBox(height: 12),
            Text(AppConstants.appName,
                textAlign: TextAlign.center, style: textTheme.headlineSmall),
            Text('Versão ${AppConstants.appVersion}',
                textAlign: TextAlign.center, style: textTheme.bodySmall),
            const SizedBox(height: 16),
            const Text(
              'O SuporteJá substitui o pedido de ajuda por telefone, e-mail ou '
              'corredor: o colaborador abre o chamado com foto e localização, '
              'e a equipe de TI acompanha tudo em um só lugar, com status e '
              'histórico em tempo real.',
              textAlign: TextAlign.center,
            ),
            const SectionTitle('Tecnologias'),
            Card(
              child: Column(
                children: [
                  for (final lib in _libraries)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.extension_outlined),
                      title: Text(lib.$1),
                      subtitle: Text(lib.$2),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Trabalho Final de Desenvolvimento Mobile III\n'
              'Análise e Desenvolvimento de Sistemas — UPF\n'
              'Desenvolvido por Leonardo Uberti',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Mapas © OpenStreetMap contributors',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
