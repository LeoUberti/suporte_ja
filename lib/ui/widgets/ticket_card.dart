import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/ticket.dart';
import '../utils/enum_ui.dart';
import 'status_chip.dart';

/// Card de um chamado na lista.
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.ticket,
    required this.onTap,
    this.showAuthor = false,
  });

  final Ticket ticket;
  final VoidCallback onTap;

  /// Mostra quem abriu (útil na visão do técnico).
  final bool showAuthor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final footer = showAuthor
        ? '${ticket.createdByName} • ${Formatters.relative(ticket.createdAt)}'
        : Formatters.relative(ticket.createdAt);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      ticket.category.icon,
                      size: 20,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          '#${ticket.shortId} • ${ticket.category.label}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(status: ticket.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ticket.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  PriorityBadge(priority: ticket.priority),
                  if (ticket.hasPhoto) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.photo_camera_outlined,
                        size: 16, color: scheme.outline),
                  ],
                  if (ticket.hasLocation) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.place_outlined, size: 16, color: scheme.outline),
                  ],
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      footer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
