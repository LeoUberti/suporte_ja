/// Enumerações do domínio. O `name` de cada valor é o que fica salvo
/// no Firestore; o `label` é o texto mostrado ao usuário.
library;

enum UserRole {
  usuario('Usuário'),
  tecnico('Técnico');

  const UserRole(this.label);
  final String label;

  static UserRole fromName(String? name) => UserRole.values.firstWhere(
        (e) => e.name == name,
        orElse: () => UserRole.usuario,
      );
}

enum TicketStatus {
  aberto('Aberto'),
  emAndamento('Em andamento'),
  resolvido('Resolvido');

  const TicketStatus(this.label);
  final String label;

  static TicketStatus fromName(String? name) => TicketStatus.values.firstWhere(
        (e) => e.name == name,
        orElse: () => TicketStatus.aberto,
      );
}

enum TicketPriority {
  baixa('Baixa'),
  media('Média'),
  alta('Alta'),
  urgente('Urgente');

  const TicketPriority(this.label);
  final String label;

  static TicketPriority fromName(String? name) =>
      TicketPriority.values.firstWhere(
        (e) => e.name == name,
        orElse: () => TicketPriority.media,
      );
}

enum TicketCategory {
  hardware('Hardware'),
  software('Software'),
  rede('Rede / Internet'),
  impressora('Impressora'),
  acesso('Acesso / Senha'),
  outro('Outro');

  const TicketCategory(this.label);
  final String label;

  static TicketCategory fromName(String? name) =>
      TicketCategory.values.firstWhere(
        (e) => e.name == name,
        orElse: () => TicketCategory.outro,
      );
}
