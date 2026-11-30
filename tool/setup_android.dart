// Ajusta a pasta android/ gerada pelo `flutter create` para o SuporteJá:
//  - adiciona as permissões de internet e localização no AndroidManifest;
//  - define o nome do app exibido no celular;
//  - garante minSdk >= 23 (exigido pelo Firebase).
//
// Uso (na raiz do projeto):  dart run tool/setup_android.dart
//
// ignore_for_file: avoid_print
import 'dart:io';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml');
  if (!manifest.existsSync()) {
    print('Pasta android/ não encontrada. Rode antes:\n'
        '  flutter create --org br.upf --project-name suporte_ja --platforms android .');
    exit(1);
  }

  // ---------- AndroidManifest.xml ----------
  var xml = manifest.readAsStringSync();
  const permissions = [
    'android.permission.INTERNET',
    'android.permission.ACCESS_FINE_LOCATION',
    'android.permission.ACCESS_COARSE_LOCATION',
  ];
  final missing = permissions.where((p) => !xml.contains('"$p"')).toList();
  if (missing.isNotEmpty) {
    final lines =
        missing.map((p) => '    <uses-permission android:name="$p"/>').join('\n');
    xml = xml.replaceFirstMapped(
      RegExp(r'<manifest[^>]*>'),
      (m) => '${m[0]}\n$lines',
    );
  }
  xml = xml.replaceFirst(
    RegExp(r'android:label="[^"]*"'),
    'android:label="SuporteJá"',
  );
  manifest.writeAsStringSync(xml);
  print('✔ AndroidManifest.xml atualizado (${missing.length} permissões adicionadas).');

  // ---------- build.gradle(.kts) ----------
  final kts = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');
  if (kts.existsSync()) {
    final content = kts.readAsStringSync().replaceFirst(
          'minSdk = flutter.minSdkVersion',
          'minSdk = maxOf(flutter.minSdkVersion, 23)',
        );
    kts.writeAsStringSync(content);
    print('✔ build.gradle.kts: minSdk >= 23.');
  } else if (groovy.existsSync()) {
    final content = groovy
        .readAsStringSync()
        .replaceFirst(RegExp(r'minSdk(Version)? (= )?flutter\.minSdkVersion'),
            'minSdkVersion Math.max(flutter.minSdkVersion, 23)');
    groovy.writeAsStringSync(content);
    print('✔ build.gradle: minSdk >= 23.');
  }

  print('\nPronto! Agora rode: flutterfire configure');
}
