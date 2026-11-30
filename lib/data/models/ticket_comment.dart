import 'package:cloud_firestore/cloud_firestore.dart';

/// Comentário ou evento do histórico de um chamado
/// (subcoleção `tickets/{id}/comments`).
class TicketComment {
  const TicketComment({
    this.id = '',
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.isSystem = false,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String text;
  final DateTime createdAt;

  /// `true` para eventos automáticos (ex.: "status alterado").
  final bool isSystem;

  factory TicketComment.fromMap(String id, Map<String, dynamic> map) =>
      TicketComment(
        id: id,
        authorId: map['authorId'] as String? ?? '',
        authorName: map['authorName'] as String? ?? '',
        text: map['text'] as String? ?? '',
        isSystem: map['isSystem'] as bool? ?? false,
        createdAt: map['createdAt'] is Timestamp
            ? (map['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'authorId': authorId,
        'authorName': authorName,
        'text': text,
        'isSystem': isSystem,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
