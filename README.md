# SuporteJá 🛠️📱

App Flutter para **abertura e acompanhamento de chamados de suporte de TI**.
O colaborador abre o chamado com foto do problema e localização; o técnico vê
todos os chamados, assume, muda o status e conversa pelo histórico, tudo em
tempo real.

> Trabalho Final de Desenvolvimento Mobile III — ADS / UPF — Leonardo Uberti

## Funcionalidades

- Cadastro e login (Firebase Authentication), recuperação de senha
- Dois perfis: **Usuário** (abre e acompanha os próprios chamados) e **Técnico** (vê todos e gerencia)
- Abertura de chamado com título, descrição, categoria, prioridade e setor
- **Foto** pela câmera ou galeria
- **Localização por GPS** exibida em mapa (OpenStreetMap)
- Lista em tempo real com busca e filtro por status
- Detalhe do chamado com histórico automático e comentários (chat)
- Técnico: assumir chamado e alterar status (Aberto → Em andamento → Resolvido)
- **Compartilhar** chamado (WhatsApp, e-mail etc.)
- Painel "Visão geral" com totais por status, prioridade e categoria
- Tema claro/escuro salvo no aparelho
- Layout responsivo (BottomNavigationBar no celular, NavigationRail em telas largas)

## Arquitetura

Arquitetura em camadas no padrão **MVC com Provider**:

```
lib/
├── main.dart                 # inicialização (Firebase, datas, prefs)
├── app.dart                  # MaterialApp + injeção de dependências (MultiProvider)
├── core/                     # código compartilhado, sem regra de negócio
│   ├── constants/            # nomes de coleções, limites, nome do app
│   ├── errors/               # AppException (mensagem amigável)
│   └── utils/                # Formatters e Validators
├── data/                     # MODEL — acesso a dados
│   ├── models/               # Ticket, TicketComment, AppUser, enums
│   ├── repositories/         # TicketRepository, UserRepository (Firestore)
│   └── services/             # Auth, câmera, GPS, compartilhamento, SharedPreferences
├── controllers/              # CONTROLLER — estado (ChangeNotifier)
│   ├── auth_controller.dart
│   ├── ticket_controller.dart
│   └── theme_controller.dart
└── ui/                       # VIEW — telas e widgets
    ├── routes/               # rotas nomeadas
    ├── theme/                # tema Material 3
    ├── utils/                # diálogos, snackbars, cores/ícones dos enums
    ├── widgets/              # componentes reutilizáveis
    └── screens/              # auth, home, tickets, dashboard, profile, about
```

Fluxo: **View** chama métodos do **Controller** → o Controller usa
**Repositories/Services** → dados voltam por `Stream` do Firestore → o Controller
chama `notifyListeners()` → as telas que usam `context.watch` são redesenhadas.

## Como rodar (passo a passo, Windows)

### 1. Instalar as ferramentas (uma vez só)

1. **Git**: https://git-scm.com/download/win
2. **Flutter SDK**: siga https://docs.flutter.dev/get-started/install/windows/mobile
   (baixe o zip, extraia em `C:\src\flutter` e adicione `C:\src\flutter\bin` ao PATH)
3. **Android Studio**: https://developer.android.com/studio. Na primeira abertura
   deixe instalar o Android SDK. Depois, em *More Actions > Virtual Device Manager*,
   crie um emulador (ou use seu celular com Depuração USB ligada).
4. **Node.js LTS**: https://nodejs.org (necessário para o Firebase CLI)
5. No terminal:
   ```bash
   flutter doctor --android-licenses     # aceite tudo com "y"
   flutter doctor                         # tudo deve ficar ✓ (Chrome/VS podem ficar ✗)
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```

### 2. Gerar a pasta Android do projeto

Na pasta do projeto:

```bash
flutter create --org br.upf --project-name suporte_ja --platforms android .
dart run tool/setup_android.dart
```

O `flutter create` só cria o que falta (não mexe no `lib/`). O script ajusta
permissões (internet, GPS), nome do app e `minSdk`.

### 3. Criar e ligar o Firebase

1. Acesse https://console.firebase.google.com → **Adicionar projeto** (pode desativar o Analytics).
2. **Authentication** → Começar → **E-mail/senha** → Ativar.
3. **Firestore Database** → Criar banco → região `southamerica-east1` (São Paulo) → modo produção.
4. Em **Firestore > Regras**, cole o conteúdo do arquivo `firestore.rules` e publique.
5. No terminal, na pasta do projeto:
   ```bash
   firebase login
   flutterfire configure --platforms=android
   ```
   Escolha o projeto criado. Isso gera `lib/firebase_options.dart` e
   `android/app/google-services.json`.

> Não usamos Firebase Storage (hoje exige plano pago). A foto é comprimida
> (~50–150 KB) e salva em Base64 no próprio documento do chamado.

### 4. Rodar

```bash
flutter pub get
flutter run
```

### 5. Gerar o APK

```bash
flutter build apk --release
```

O arquivo fica em `build/app/outputs/flutter-apk/app-release.apk`.

### Testes

```bash
flutter test
flutter analyze
```

## Para testar como técnico

Crie duas contas: uma como **Usuário** (abre chamados) e outra como **Técnico de TI**
(no cadastro). O técnico vê todos os chamados e pode assumir/alterar status.

> Em um ambiente real, o papel de técnico seria definido por um administrador,
> não escolhido no cadastro. Aqui fica livre para facilitar a demonstração.

## Problemas comuns

| Problema | Solução |
|---|---|
| `Firebase ainda não configurado` | Rode o passo 3 (`flutterfire configure`). |
| Erro de versão no `flutter pub get` | `flutter pub upgrade --major-versions` |
| `minSdkVersion` / `minSdk` muito baixo | Rode `dart run tool/setup_android.dart` de novo. |
| Lista vazia com erro "Não foi possível carregar" | Confira se as regras do `firestore.rules` foram publicadas. |
| Mapa não aparece | O aparelho/emulador precisa de internet. |
| GPS no emulador | No emulador, `...` > *Location* > defina um ponto e clique *Set location*. |

## Tecnologias

Flutter 3 / Dart 3 · Firebase Auth · Cloud Firestore · Provider · SharedPreferences ·
image_picker · geolocator · flutter_map + latlong2 (OpenStreetMap) · share_plus · intl

## Referências

- Documentação Flutter: https://docs.flutter.dev
- FlutterFire: https://firebase.google.com/docs/flutter/setup
- Provider: https://pub.dev/packages/provider
- flutter_map: https://docs.fleaflet.dev
- Tiles: © OpenStreetMap contributors
