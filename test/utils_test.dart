import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:suporte_ja/core/utils/formatters.dart';
import 'package:suporte_ja/core/utils/validators.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('Validators', () {
    test('e-mail', () {
      expect(Validators.email('leo@upf.br'), isNull);
      expect(Validators.email('leo@'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('senha', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('123'), isNotNull);
    });

    test('tamanho mínimo', () {
      expect(Validators.minLength('abc', 5, field: 'Título'), contains('5'));
      expect(Validators.minLength('abcdef', 5), isNull);
    });
  });

  group('Formatters', () {
    final now = DateTime(2026, 11, 30, 12);

    test('tempo relativo', () {
      expect(Formatters.relative(now, now: now), 'agora');
      expect(
        Formatters.relative(now.subtract(const Duration(minutes: 5)), now: now),
        'há 5 min',
      );
      expect(
        Formatters.relative(now.subtract(const Duration(hours: 3)), now: now),
        'há 3 h',
      );
      expect(
        Formatters.relative(DateTime(2026, 10, 1), now: now),
        '01/10/26',
      );
    });

    test('data e hora', () {
      expect(Formatters.dateTime(DateTime(2026, 2, 17, 9, 5)),
          '17/02/2026 às 09:05');
    });
  });
}
