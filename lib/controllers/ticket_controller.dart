import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/app_user.dart';
import '../data/models/enums.dart';
import '../data/models/ticket.dart';
import '../data/models/ticket_comment.dart';
import '../data/repositories/ticket_repository.dart';

/// Estado dos chamados: lista em tempo real, filtros, busca,
/// estatísticas e ações (abrir, comentar, alterar status, excluir).
class TicketController extends ChangeNotifier {
  TicketController(this._repository);

  final TicketRepository _repository;
  StreamSubscription<List<Ticket>>? _subscription;

  AppUser? _user;
  List<Ticket> _tickets = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _loadError;
  String? _lastError;
  TicketStatus? _statusFilter;
  String _search = '';

  // ---------------- Getters ----------------
  AppUser? get currentUser => _user;
  List<Ticket> get allTickets => List.unmodifiable(_tickets);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get loadError => _loadError;
  String? get lastError => _lastError;
  TicketStatus? get statusFilter => _statusFilter;
  String get search => _search;
  bool get canManage => _user?.isTecnico ?? false;

  List<Ticket> get filteredTickets {
    Iterable<Ticket> result = _tickets;
    if (_statusFilter != null) {
      result = result.where((t) => t.status == _statusFilter);
    }
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      result = result.where(
        (t) =>
            t.title.toLowerCase().contains(q) ||
            t.description.toLowerCase().contains(q) ||
            t.shortId.toLowerCase().contains(q) ||
            t.createdByName.toLowerCase().contains(q),
      );
    }
    return result.toList();
  }

  int countByStatus(TicketStatus status) =>
      _tickets.where((t) => t.status == status).length;

  Map<TicketPriority, int> get countByPriority => {
        for (final p in TicketPriority.values)
          p: _tickets.where((t) => t.priority == p).length,
      };

  Map<TicketCategory, int> get countByCategory => {
        for (final c in TicketCategory.values)
          c: _tickets.where((t) => t.category == c).length,
      };

  bool canDelete(Ticket ticket) =>
      _user != null &&
      ticket.createdById == _user!.uid &&
      ticket.status == TicketStatus.aberto;

  // ---------------- Sessão ----------------

  /// Chamado pelo ProxyProvider sempre que o usuário logado muda.
  /// Técnico enxerga todos os chamados; usuário comum só os seus.
  void bindUser(AppUser? user) {
    final sameUser = user?.uid == _user?.uid && user?.role == _user?.role;
    _user = user;
    if (sameUser) return;

    _subscription?.cancel();
    _subscription = null;
    _tickets = [];
    _statusFilter = null;
    _search = '';
    _loadError = null;

    if (user == null) {
      _isLoading = false;
      return;
    }

    _isLoading = true;
    _subscription = _repository
        .watchTickets(createdById: user.isTecnico ? null : user.uid)
        .listen(
      (list) {
        _tickets = list;
        _isLoading = false;
        _loadError = null;
        notifyListeners();
      },
      onError: (Object error) {
        debugPrint('TicketController: $error');
        _isLoading = false;
        _loadError = 'Não foi possível carregar os chamados.';
        notifyListeners();
      },
    );
  }

  // ---------------- Filtros ----------------
  void setStatusFilter(TicketStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setSearch(String value) {
    _search = value.trim();
    notifyListeners();
  }

  // ---------------- Streams de detalhe ----------------
  Stream<Ticket?> watchTicket(String id) => _repository.watchTicket(id);

  Stream<List<TicketComment>> watchComments(String id) =>
      _repository.watchComments(id);

  // ---------------- Ações ----------------

  /// Abre um novo chamado. Retorna o id criado ou `null` em caso de erro.
  Future<String?> createTicket({
    required String title,
    required String description,
    required TicketCategory category,
    required TicketPriority priority,
    String sector = '',
    String? photoBase64,
    double? latitude,
    double? longitude,
  }) async {
    final user = _user;
    if (user == null) return null;

    _isSaving = true;
    _lastError = null;
    notifyListeners();
    try {
      final now = DateTime.now();
      final ticket = Ticket(
        title: title.trim(),
        description: description.trim(),
        category: category,
        priority: priority,
        sector: sector.trim(),
        photoBase64: photoBase64,
        latitude: latitude,
        longitude: longitude,
        createdById: user.uid,
        createdByName: user.name,
        createdAt: now,
        updatedAt: now,
      );
      final id = await _repository.createTicket(ticket);
      await _repository.addComment(
        id,
        TicketComment(
          authorId: user.uid,
          authorName: user.name,
          text: 'Chamado aberto por ${user.name}.',
          isSystem: true,
          createdAt: now,
        ),
      );
      return id;
    } catch (e) {
      debugPrint('TicketController.createTicket: $e');
      _lastError = 'Não foi possível abrir o chamado. Verifique sua conexão.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Técnico altera o status. Se o chamado ainda não tem responsável,
  /// o técnico passa a ser o responsável.
  Future<bool> changeStatus(Ticket ticket, TicketStatus status) async {
    final user = _user;
    if (user == null || !user.isTecnico) return false;
    _lastError = null;
    try {
      final assign =
          ticket.assignedToId == null && status != TicketStatus.aberto;
      await _repository.updateStatus(
        ticket.id,
        status,
        assignedToId: assign ? user.uid : null,
        assignedToName: assign ? user.name : null,
      );
      await _repository.addComment(
        ticket.id,
        TicketComment(
          authorId: user.uid,
          authorName: user.name,
          text: '${user.name} alterou o status para "${status.label}".',
          isSystem: true,
          createdAt: DateTime.now(),
        ),
      );
      return true;
    } catch (e) {
      debugPrint('TicketController.changeStatus: $e');
      _lastError = 'Não foi possível alterar o status.';
      return false;
    }
  }

  Future<bool> addComment(String ticketId, String text) async {
    final user = _user;
    if (user == null || text.trim().isEmpty) return false;
    _lastError = null;
    try {
      await _repository.addComment(
        ticketId,
        TicketComment(
          authorId: user.uid,
          authorName: user.name,
          text: text.trim(),
          createdAt: DateTime.now(),
        ),
      );
      return true;
    } catch (e) {
      debugPrint('TicketController.addComment: $e');
      _lastError = 'Não foi possível enviar o comentário.';
      return false;
    }
  }

  Future<bool> deleteTicket(String id) async {
    _lastError = null;
    try {
      await _repository.deleteTicket(id);
      return true;
    } catch (e) {
      debugPrint('TicketController.deleteTicket: $e');
      _lastError = 'Não foi possível excluir o chamado.';
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
