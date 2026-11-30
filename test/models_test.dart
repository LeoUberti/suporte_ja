import 'package:flutter_test/flutter_test.dart';
import 'package:suporte_ja/data/models/app_user.dart';
import 'package:suporte_ja/data/models/enums.dart';
import 'package:suporte_ja/data/models/ticket.dart';
import 'package:suporte_ja/data/models/ticket_comment.dart';

void main() {
  group('Ticket', () {
    final now = DateTime(2026, 11, 30, 10, 30);
    final ticket = Ticket(
      id: 'abc123xyz789',
      title: 'Impressora não imprime',
      description: 'A impressora do financeiro está com papel atolado.',
      category: TicketCategory.impressora,
      priority: TicketPriority.alta,
      createdById: 'user-1',
      createdByName: 'Maria Silva',
      sector: 'Financeiro',
      latitude: -28.0667,
      longitude: -52.0097,
      createdAt: now,
      updatedAt: now,
    );

    test('toMap/fromMap preserva os dados', () {
      final copy = Ticket.fromMap(ticket.id, ticket.toMap());
      expect(copy.title, ticket.title);
      expect(copy.category, TicketCategory.impressora);
      expect(copy.priority, TicketPriority.alta);
      expect(copy.status, TicketStatus.aberto);
      expect(copy.createdAt, now);
      expect(copy.hasLocation, isTrue);
      expect(copy.hasPhoto, isFalse);
    });

    test('shortId usa os 6 primeiros caracteres em maiúsculo', () {
      expect(ticket.shortId, 'ABC123');
    });

    test('valores desconhecidos caem no padrão', () {
      final t = Ticket.fromMap('x', {'status': 'xpto', 'priority': null});
      expect(t.status, TicketStatus.aberto);
      expect(t.priority, TicketPriority.media);
      expect(t.category, TicketCategory.outro);
    });

    test('texto de compartilhamento contém as informações principais', () {
      final text = ticket.toShareText();
      expect(text, contains('#ABC123'));
      expect(text, contains('Prioridade: Alta'));
      expect(text, contains('openstreetmap.org'));
    });
  });

  group('AppUser', () {
    test('iniciais', () {
      AppUser user(String name) =>
          AppUser(uid: '1', name: name, email: 'a@b.com', role: UserRole.usuario);
      expect(user('Leonardo Uberti').initials, 'LU');
      expect(user('Ana').initials, 'A');
      expect(user('  ').initials, '?');
    });

    test('papel é lido do mapa', () {
      final u = AppUser.fromMap('1', {'name': 'João', 'role': 'tecnico'});
      expect(u.isTecnico, isTrue);
    });
  });

  test('TicketComment toMap/fromMap', () {
    final c = TicketComment(
      authorId: 'u',
      authorName: 'Ana',
      text: 'Já estou indo aí',
      createdAt: DateTime(2026, 1, 1),
      isSystem: false,
    );
    final copy = TicketComment.fromMap('id', c.toMap());
    expect(copy.text, c.text);
    expect(copy.createdAt, c.createdAt);
  });
}
