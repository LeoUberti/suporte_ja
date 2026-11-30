import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/ticket_controller.dart';
import '../../../data/models/enums.dart';
import '../../utils/enum_ui.dart';
import '../../widgets/common_widgets.dart';

/// Aba "Visão geral": números dos chamados por status, prioridade e
/// categoria.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TicketController>();
    final scheme = Theme.of(context).colorScheme;
    final total = controller.allTickets.length;

    if (controller.isLoading && total == 0) {
      return const Center(child: CircularProgressIndicator());
    }

    final resolved = controller.countByStatus(TicketStatus.resolvido);
    final byPriority = controller.countByPriority;
    final byCategory = controller.countByCategory;

    return ResponsiveCenter(
      maxWidth: 900,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            controller.canManage ? 'Todos os chamados' : 'Seus chamados',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 700 ? 4 : 2;
              final width =
                  (constraints.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _StatCard(
                    width: width,
                    label: 'Total',
                    value: total,
                    icon: Icons.all_inbox,
                    color: scheme.primary,
                  ),
                  for (final s in TicketStatus.values)
                    _StatCard(
                      width: width,
                      label: s.label,
                      value: controller.countByStatus(s),
                      icon: s.icon,
                      color: s.color,
                    ),
                ],
              );
            },
          ),
          if (total > 0) ...[
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.verified_outlined),
                title: const Text('Taxa de resolução'),
                trailing: Text(
                  '${(resolved / total * 100).round()}%',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          ],
          const SectionTitle('Por prioridade'),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final p in TicketPriority.values.reversed)
                    _BarRow(
                      label: p.label,
                      value: byPriority[p] ?? 0,
                      total: total,
                      color: p.color,
                    ),
                ],
              ),
            ),
          ),
          const SectionTitle('Por categoria'),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final c in TicketCategory.values)
                    _BarRow(
                      label: c.label,
                      value: byCategory[c] ?? 0,
                      total: total,
                      color: scheme.primary,
                      icon: c.icon,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final double width;
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(
                '$value',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(label, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.label,
    required this.value,
    required this.total,
    required this.color,
    this.icon,
  });

  final String label;
  final int value;
  final int total;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 6)],
              Expanded(child: Text(label)),
              Text('$value', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : value / total,
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }
}
