import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';
import '../models/enums.dart';
import '../models/ticket.dart';
import '../models/ticket_comment.dart';

/// Acesso aos chamados e comentários no Firestore.
///
/// O Firestore guarda os dados em cache no aparelho, então a lista
/// continua disponível ao fechar e abrir o app, inclusive offline.
class TicketRepository {
  TicketRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _tickets =>
      _db.collection(AppConstants.ticketsCollection);

  CollectionReference<Map<String, dynamic>> _comments(String ticketId) =>
      _tickets.doc(ticketId).collection(AppConstants.commentsCollection);

  /// Lista em tempo real. Se [createdById] for informado, traz só os
  /// chamados daquele usuário; senão traz todos (visão do técnico).
  ///
  /// A ordenação é feita no app para não exigir índice composto.
  Stream<List<Ticket>> watchTickets({String? createdById}) {
    Query<Map<String, dynamic>> query = _tickets;
    if (createdById != null) {
      query = query.where('createdById', isEqualTo: createdById);
    }
    return query.snapshots().map((snapshot) {
      final list =
          snapshot.docs.map((d) => Ticket.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<Ticket?> watchTicket(String id) =>
      _tickets.doc(id).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : Ticket.fromMap(doc.id, data);
      });

  Future<String> createTicket(Ticket ticket) async {
    final ref = _tickets.doc();
    await ref.set(ticket.toMap());
    return ref.id;
  }

  Future<void> updateStatus(
    String id,
    TicketStatus status, {
    String? assignedToId,
    String? assignedToName,
  }) =>
      _tickets.doc(id).update({
        'status': status.name,
        'updatedAt': Timestamp.now(),
        if (assignedToId != null) 'assignedToId': assignedToId,
        if (assignedToName != null) 'assignedToName': assignedToName,
      });

  /// Exclui o chamado e todos os seus comentários em uma única operação.
  Future<void> deleteTicket(String id) async {
    final comments = await _comments(id).get();
    final batch = _db.batch();
    for (final comment in comments.docs) {
      batch.delete(comment.reference);
    }
    batch.delete(_tickets.doc(id));
    await batch.commit();
  }

  Stream<List<TicketComment>> watchComments(String ticketId) =>
      _comments(ticketId).orderBy('createdAt').snapshots().map(
            (snapshot) => snapshot.docs
                .map((d) => TicketComment.fromMap(d.id, d.data()))
                .toList(),
          );

  Future<void> addComment(String ticketId, TicketComment comment) async {
    await _comments(ticketId).add(comment.toMap());
    await _tickets.doc(ticketId).update({'updatedAt': Timestamp.now()});
  }
}
