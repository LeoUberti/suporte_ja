import 'package:flutter/material.dart';

import '../../data/models/enums.dart';

/// Cores e ícones dos enums. Ficam na camada de UI para que os models
/// não dependam do Flutter.
extension TicketStatusUi on TicketStatus {
  Color get color => switch (this) {
        TicketStatus.aberto => const Color(0xFF1E88E5),
        TicketStatus.emAndamento => const Color(0xFFF57C00),
        TicketStatus.resolvido => const Color(0xFF2E7D32),
      };

  IconData get icon => switch (this) {
        TicketStatus.aberto => Icons.inbox_outlined,
        TicketStatus.emAndamento => Icons.build_circle_outlined,
        TicketStatus.resolvido => Icons.check_circle_outline,
      };
}

extension TicketPriorityUi on TicketPriority {
  Color get color => switch (this) {
        TicketPriority.baixa => const Color(0xFF607D8B),
        TicketPriority.media => const Color(0xFF3949AB),
        TicketPriority.alta => const Color(0xFFEF6C00),
        TicketPriority.urgente => const Color(0xFFD32F2F),
      };

  IconData get icon => switch (this) {
        TicketPriority.baixa => Icons.keyboard_arrow_down,
        TicketPriority.media => Icons.drag_handle,
        TicketPriority.alta => Icons.keyboard_arrow_up,
        TicketPriority.urgente => Icons.priority_high,
      };
}

extension TicketCategoryUi on TicketCategory {
  IconData get icon => switch (this) {
        TicketCategory.hardware => Icons.computer,
        TicketCategory.software => Icons.apps,
        TicketCategory.rede => Icons.wifi,
        TicketCategory.impressora => Icons.print_outlined,
        TicketCategory.acesso => Icons.lock_outline,
        TicketCategory.outro => Icons.help_outline,
      };
}
