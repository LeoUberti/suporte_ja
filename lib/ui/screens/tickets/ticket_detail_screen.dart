import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/ticket_controller.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/ticket.dart';
import '../../../data/models/ticket_comment.dart';
import '../../../data/services/share_service.dart';
import '../../utils/dialogs.dart';
import '../../utils/enum_ui.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/location_map.dart';
import '../../widgets/status_chip.dart';

/// Detalhe do chamado em tempo real: dados, foto, mapa, ações do
/// técnico e histórico de comentários.
class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  late final Stream<Ticket?> _ticketStream;
  late final Stream<List<TicketComment>> _commentsStream;
  final _commentController = TextEditingController();
  bool _sending = false;

  // Cache da foto decodificada (evita decodificar a cada rebuild).
  String? _photoKey;
  Uint8List? _photoBytes;

  @override
  void initState() {
    super.initState();
    final controller = context.read<TicketController>();
    _ticketStream = controller.watchTicket(widget.ticketId);
    _commentsStream = controller.watchComments(widget.ticketId);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Uint8List? _photoOf(Ticket ticket) {
    if (_photoKey != ticket.photoBase64) {
      _photoKey = ticket.photoBase64;
      _photoBytes = ticket.photoBytes;
    }
    return _photoBytes;
  }

  // ---------------- Ações ----------------
  Future<void> _share(Ticket ticket) async {
    try {
      await context.read<ShareService>().shareText(
            ticket.toShareText(),
            subject: 'Chamado #${ticket.shortId}',
          );
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, 'Não foi possível compartilhar.', error: true);
      }
    }
  }

  Future<void> _delete(Ticket ticket) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Excluir chamado?',
      message: 'O chamado #${ticket.shortId} e seu histórico serão apagados.',
      confirmLabel: 'Excluir',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final controller = context.read<TicketController>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    final ok = await controller.deleteTicket(ticket.id);
    messenger.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text(ok
          ? 'Chamado #${ticket.shortId} excluído.'
          : controller.lastError ?? 'Erro ao excluir.'),
    ));
  }

  Future<void> _changeStatus(Ticket ticket, [TicketStatus? direct]) async {
    final selected = direct ??
        await showDialog<TicketStatus>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: const Text('Alterar status'),
            children: [
              for (final s in TicketStatus.values)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, s),
                  child: Row(
                    children: [
                      Icon(s.icon, color: s.color),
                      const SizedBox(width: 12),
                      Expanded(child: Text(s.label)),
                      if (s == ticket.status) const Icon(Icons.check),
                    ],
                  ),
                ),
            ],
          ),
        );
    if (selected == null || selected == ticket.status || !mounted) return;

    final controller = context.read<TicketController>();
    final ok = await controller.changeStatus(ticket, selected);
    if (!mounted) return;
    showAppSnackBar(
      context,
      ok
          ? 'Status alterado para "${selected.label}".'
          : controller.lastError ?? 'Erro ao alterar status.',
      error: !ok,
    );
  }

  Future<void> _sendComment(Ticket ticket) async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    final controller = context.read<TicketController>();
    setState(() => _sending = true);
    final ok = await controller.addComment(ticket.id, text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      _commentController.clear();
      FocusScope.of(context).unfocus();
    } else {
      showAppSnackBar(context, controller.lastError ?? 'Erro ao comentar.',
          error: true);
    }
  }

  void _openPhoto(Uint8List bytes) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(child: InteractiveViewer(child: Image.memory(bytes))),
            Positioned(
              top: 8,
              right: 8,
              child: SafeArea(
                child: IconButton(
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Build ----------------
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Ticket?>(
      stream: _ticketStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Chamado')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final ticket = snapshot.data;
        if (ticket == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Chamado')),
            body: const EmptyState(
              icon: Icons.search_off,
              title: 'Chamado não encontrado',
              message: 'Ele pode ter sido excluído.',
            ),
          );
        }
        return _buildContent(ticket);
      },
    );
  }

  Widget _buildContent(Ticket ticket) {
    final controller = context.watch<TicketController>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Chamado #${ticket.shortId}'),
        actions: [
          IconButton(
            tooltip: 'Compartilhar',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _share(ticket),
          ),
          if (controller.canDelete(ticket))
            IconButton(
              tooltip: 'Excluir',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(ticket),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final info = _infoSection(ticket, controller.canManage);
                final comments = _commentsSection(controller);
                // Tela larga: informações e histórico lado a lado.
                if (constraints.maxWidth >= 840) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: info,
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        flex: 2,
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: comments,
                        ),
                      ),
                    ],
                  );
                }
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [...info, ...comments],
                );
              },
            ),
          ),
          _commentInput(ticket),
        ],
      ),
    );
  }

  List<Widget> _infoSection(Ticket ticket, bool canManage) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final photo = _photoOf(ticket);

    return [
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(ticket.category.icon,
                        color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(ticket.title, style: theme.textTheme.titleLarge),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusChip(status: ticket.status),
                  PriorityBadge(priority: ticket.priority),
                ],
              ),
              const Divider(height: 28),
              _InfoRow(Icons.category_outlined, 'Categoria', ticket.category.label),
              _InfoRow(Icons.person_outline, 'Aberto por', ticket.createdByName),
              _InfoRow(Icons.apartment, 'Setor',
                  ticket.sector.isEmpty ? '—' : ticket.sector),
              _InfoRow(Icons.schedule, 'Aberto em',
                  Formatters.dateTime(ticket.createdAt)),
              _InfoRow(Icons.update, 'Última atualização',
                  Formatters.relative(ticket.updatedAt)),
              _InfoRow(Icons.engineering_outlined, 'Técnico responsável',
                  ticket.assignedToName ?? 'Ainda não atribuído'),
            ],
          ),
        ),
      ),
      if (canManage) ...[
        const SizedBox(height: 12),
        Row(
          children: [
            if (ticket.status == TicketStatus.aberto) ...[
              Expanded(
                child: FilledButton.icon(
                  onPressed: () =>
                      _changeStatus(ticket, TicketStatus.emAndamento),
                  icon: const Icon(Icons.pan_tool_outlined),
                  label: const Text('Assumir'),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _changeStatus(ticket),
                icon: const Icon(Icons.sync_alt),
                label: const Text('Alterar status'),
              ),
            ),
          ],
        ),
      ],
      const SectionTitle('Descrição'),
      Text(ticket.description, style: theme.textTheme.bodyLarge),
      if (photo != null) ...[
        const SectionTitle('Foto'),
        GestureDetector(
          onTap: () => _openPhoto(photo),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              photo,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('Toque para ampliar', style: theme.textTheme.bodySmall),
      ],
      if (ticket.hasLocation) ...[
        const SectionTitle('Localização'),
        LocationMap(latitude: ticket.latitude!, longitude: ticket.longitude!),
        const SizedBox(height: 4),
        Text(
          Formatters.coordinates(ticket.latitude!, ticket.longitude!),
          style: theme.textTheme.bodySmall,
        ),
      ],
    ];
  }

  List<Widget> _commentsSection(TicketController controller) {
    return [
      const SectionTitle('Histórico e comentários'),
      StreamBuilder<List<TicketComment>>(
        stream: _commentsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: LinearProgressIndicator(),
            );
          }
          final comments = snapshot.data!;
          if (comments.isEmpty) {
            return const Text('Nenhum comentário ainda.');
          }
          return Column(
            children: [
              for (final c in comments)
                _CommentTile(
                  comment: c,
                  isMine: c.authorId == controller.currentUser?.uid,
                ),
            ],
          );
        },
      ),
      const SizedBox(height: 16),
    ];
  }

  Widget _commentInput(Ticket ticket) {
    return Material(
      elevation: 6,
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Escreva um comentário...',
                    isDense: true,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Enviar',
                onPressed: _sending ? null : () => _sendComment(ticket),
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.outline),
          const SizedBox(width: 12),
          SizedBox(
            width: 150,
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment, required this.isMine});

  final TicketComment comment;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (comment.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(Icons.history, size: 16, color: scheme.outline),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                comment.text,
                style: theme.textTheme.bodySmall
                    ?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
            Text(Formatters.relative(comment.createdAt),
                style: theme.textTheme.bodySmall),
          ],
        ),
      );
    }

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMine ? scheme.primaryContainer : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isMine ? 'Você' : comment.authorName,
              style: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(comment.text),
            const SizedBox(height: 4),
            Text(Formatters.relative(comment.createdAt),
                style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
