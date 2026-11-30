import 'enums.dart';

/// Perfil do usuário salvo na coleção `users` do Firestore.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.sector = '',
  });

  final String uid;
  final String name;
  final String email;
  final UserRole role;

  /// Setor/local de trabalho (ex.: "Financeiro - 2º andar").
  final String sector;

  bool get isTecnico => role == UserRole.tecnico;

  /// Iniciais para o avatar ("Leonardo Uberti" -> "LU").
  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) => AppUser(
        uid: uid,
        name: map['name'] as String? ?? '',
        email: map['email'] as String? ?? '',
        role: UserRole.fromName(map['role'] as String?),
        sector: map['sector'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role.name,
        'sector': sector,
      };

  AppUser copyWith({String? name, String? sector}) => AppUser(
        uid: uid,
        name: name ?? this.name,
        email: email,
        role: role,
        sector: sector ?? this.sector,
      );
}
