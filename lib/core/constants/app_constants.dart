/// Constantes globais do aplicativo.
class AppConstants {
  AppConstants._();

  static const appName = 'SuporteJá';
  static const appVersion = '1.0.0';
  static const appSlogan = 'Seu suporte de TI na palma da mão';

  // Coleções do Firestore
  static const usersCollection = 'users';
  static const ticketsCollection = 'tickets';
  static const commentsCollection = 'comments';

  /// Tamanho máximo da foto (já comprimida) salva no Firestore.
  /// Um documento do Firestore aceita no máximo 1 MiB.
  static const maxPhotoBytes = 700 * 1024;

  /// Identificação exigida pela política de uso dos tiles do OpenStreetMap.
  static const mapUserAgent = 'br.upf.suporteja';
}
