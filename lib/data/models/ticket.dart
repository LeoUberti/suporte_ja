import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'enums.dart';

/// Chamado de suporte (coleção `tickets` do Firestore).
class Ticket {
  const Ticket({
    this.id = '',
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    this.status = TicketStatus.aberto,
    required this.createdById,
    required this.createdByName,
    this.sector = '',
    this.photoBase64,
    this.latitude,
    this.longitude,
    this.assignedToId,
    this.assignedToName,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final TicketCategory category;
  final TicketPriority priority;
  final TicketStatus status;
  final String createdById;
  final String createdByName;
  final String sector;

  /// Foto comprimida em Base64 (evita depender do Firebase Storage,
  /// que exige plano pago).
  final String? photoBase64;
  final double? latitude;
  final double? longitude;

  /// Técnico responsável (preenchido quando alguém assume o chamado).
  final String? assignedToId;
  final String? assignedToName;

  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasPhoto => photoBase64 != null && photoBase64!.isNotEmpty;
  bool get hasLocation => latitude != null && longitude != null;

  Uint8List? get photoBytes => hasPhoto ? base64Decode(photoBase64!) : null;

  /// Número curto para exibir (6 primeiros caracteres do id).
  String get shortId =>
      (id.length >= 6 ? id.substring(0, 6) : id).toUpperCase();

  factory Ticket.fromMap(String id, Map<String, dynamic> map) => Ticket(
        id: id,
        title: map['title'] as String? ?? '',
        description: map['description'] as String? ?? '',
        category: TicketCategory.fromName(map['category'] as String?),
        priority: TicketPriority.fromName(map['priority'] as String?),
        status: TicketStatus.fromName(map['status'] as String?),
        createdById: map['createdById'] as String? ?? '',
        createdByName: map['createdByName'] as String? ?? '',
        sector: map['sector'] as String? ?? '',
        photoBase64: map['photoBase64'] as String?,
        latitude: (map['latitude'] as num?)?.toDouble(),
        longitude: (map['longitude'] as num?)?.toDouble(),
        assignedToId: map['assignedToId'] as String?,
        assignedToName: map['assignedToName'] as String?,
        createdAt: _toDate(map['createdAt']),
        updatedAt: _toDate(map['updatedAt']),
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'category': category.name,
        'priority': priority.name,
        'status': status.name,
        'createdById': createdById,
        'createdByName': createdByName,
        'sector': sector,
        'photoBase64': photoBase64,
        'latitude': latitude,
        'longitude': longitude,
        'assignedToId': assignedToId,
        'assignedToName': assignedToName,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  /// Texto usado no compartilhamento nativo.
  String toShareText() {
    final buffer = StringBuffer()
      ..writeln('Chamado #$shortId — $title')
      ..writeln('Status: ${status.label}')
      ..writeln('Prioridade: ${priority.label}')
      ..writeln('Categoria: ${category.label}')
      ..write('Aberto por: $createdByName')
      ..writeln(sector.isNotEmpty ? ' ($sector)' : '')
      ..writeln()
      ..write(description);
    if (hasLocation) {
      buffer
        ..writeln()
        ..writeln()
        ..write('Local: https://www.openstreetmap.org/'
            '?mlat=$latitude&mlon=$longitude#map=18/$latitude/$longitude');
    }
    return buffer.toString();
  }

  static DateTime _toDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }
}
