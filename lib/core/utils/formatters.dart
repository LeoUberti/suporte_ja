import 'package:intl/intl.dart';

/// Funções de formatação usadas nas telas.
class Formatters {
  Formatters._();

  static final _dateTime = DateFormat("dd/MM/yyyy 'às' HH:mm", 'pt_BR');
  static final _shortDate = DateFormat('dd/MM/yy', 'pt_BR');

  static String dateTime(DateTime date) => _dateTime.format(date);

  /// Tempo relativo: "agora", "há 5 min", "há 2 h", "há 3 d" ou a data.
  static String relative(DateTime date, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(date);
    if (diff.inMinutes < 1) return 'agora';
    if (diff.inMinutes < 60) return 'há ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'há ${diff.inHours} h';
    if (diff.inDays < 7) return 'há ${diff.inDays} d';
    return _shortDate.format(date);
  }

  static String coordinates(double latitude, double longitude) =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}
