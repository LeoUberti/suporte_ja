import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/ticket_controller.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/ticket.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/ticket_card.dart';

/// Aba "Chamados": busca, filtros por status e lista/grade responsiva.
class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key});

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _open(Ticket ticket) =>
      Navigator.pushNamed(context, AppRoutes.ticketDetail, arguments: ticket.id);

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TicketController>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: TextField(
            controller: _searchController,
            onChanged: controller.setSearch,
            textInputAction: TextInputAction.search,
            decoration: AppDecorations.input(
              'Buscar',
              Icons.search,
              hint: 'Título, descrição, nº ou nome',
            ).copyWith(
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        controller.setSearch('');
                      },
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              _filterChip(controller, null, 'Todos', controller.allTickets.length),
              for (final s in TicketStatus.values)
                _filterChip(controller, s, s.label, controller.countByStatus(s)),
            ],
          ),
        ),
        Expanded(child: _buildBody(controller)),
      ],
    );
  }

  Widget _filterChip(
    TicketController controller,
    TicketStatus? status,
    String label,
    int count,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        label: Text('$label ($count)'),
        selected: controller.statusFilter == status,
        onSelected: (_) => controller.setStatusFilter(status),
      ),
    );
  }

  Widget _buildBody(TicketController controller) {
    final tickets = controller.filteredTickets;
    final isTecnico = controller.canManage;

    if (controller.isLoading && controller.allTickets.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.loadError != null && controller.allTickets.isEmpty) {
      return EmptyState(
        icon: Icons.cloud_off,
        title: 'Ops!',
        message: controller.loadError!,
      );
    }
    if (tickets.isEmpty) {
      final noTickets = controller.allTickets.isEmpty;
      return EmptyState(
        icon: noTickets ? Icons.inbox_outlined : Icons.search_off,
        title: noTickets ? 'Nenhum chamado ainda' : 'Nada encontrado',
        message: noTickets
            ? (isTecnico
                ? 'Quando alguém abrir um chamado, ele aparece aqui.'
                : 'Toque em "Novo chamado" para pedir ajuda ao suporte.')
            : 'Tente outro filtro ou termo de busca.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const padding = EdgeInsets.fromLTRB(12, 0, 12, 96);
        // Tablet / paisagem: grade com várias colunas.
        if (constraints.maxWidth >= 640) {
          return GridView.builder(
            padding: padding,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 420,
              mainAxisExtent: 190,
            ),
            itemCount: tickets.length,
            itemBuilder: (_, i) => TicketCard(
              ticket: tickets[i],
              showAuthor: isTecnico,
              onTap: () => _open(tickets[i]),
            ),
          );
        }
        return ListView.builder(
          padding: padding,
          itemCount: tickets.length,
          itemBuilder: (_, i) => TicketCard(
            ticket: tickets[i],
            showAuthor: isTecnico,
            onTap: () => _open(tickets[i]),
          ),
        );
      },
    );
  }
}
