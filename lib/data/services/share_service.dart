import 'package:share_plus/share_plus.dart';

/// Recurso do dispositivo: menu de compartilhamento nativo
/// (WhatsApp, e-mail, Teams etc.).
class ShareService {
  Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}
