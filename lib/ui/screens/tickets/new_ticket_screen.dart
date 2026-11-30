import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../controllers/auth_controller.dart';
import '../../../controllers/ticket_controller.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/enums.dart';
import '../../../data/services/camera_service.dart';
import '../../../data/services/location_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/dialogs.dart';
import '../../utils/enum_ui.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/location_map.dart';

/// Formulário de abertura de chamado, com foto (câmera/galeria) e
/// localização (GPS) opcionais.
class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({super.key});

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  late final TextEditingController _sector;

  TicketCategory _category = TicketCategory.hardware;
  TicketPriority _priority = TicketPriority.media;

  String? _photoBase64;
  Uint8List? _photoBytes;
  double? _latitude;
  double? _longitude;
  bool _loadingPhoto = false;
  bool _loadingLocation = false;

  @override
  void initState() {
    super.initState();
    _sector = TextEditingController(
      text: context.read<AuthController>().user?.sector ?? '',
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _sector.dispose();
    super.dispose();
  }

  bool get _isDirty =>
      _title.text.isNotEmpty ||
      _description.text.isNotEmpty ||
      _photoBase64 != null;

  bool get _hasLocation => _latitude != null && _longitude != null;

  // ---------------- Câmera ----------------
  Future<void> _pickPhoto({required bool fromCamera}) async {
    final camera = context.read<CameraService>();
    setState(() => _loadingPhoto = true);
    try {
      final base64 = await camera.pickPhotoBase64(fromCamera: fromCamera);
      if (base64 != null && mounted) {
        setState(() {
          _photoBase64 = base64;
          _photoBytes = base64Decode(base64);
        });
      }
    } on AppException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loadingPhoto = false);
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tirar foto'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(fromCamera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Escolher da galeria'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(fromCamera: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- GPS ----------------
  Future<void> _toggleLocation(bool enable) async {
    if (!enable) {
      setState(() {
        _latitude = null;
        _longitude = null;
      });
      return;
    }
    final location = context.read<LocationService>();
    setState(() => _loadingLocation = true);
    try {
      final position = await location.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
    } on AppException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  // ---------------- Envio ----------------
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<TicketController>();
    final id = await controller.createTicket(
      title: _title.text,
      description: _description.text,
      category: _category,
      priority: _priority,
      sector: _sector.text,
      photoBase64: _photoBase64,
      latitude: _latitude,
      longitude: _longitude,
    );
    if (!mounted) return;
    if (id == null) {
      showAppSnackBar(context, controller.lastError ?? 'Erro ao abrir chamado.',
          error: true);
      return;
    }
    showAppSnackBar(
      context,
      'Chamado #${id.substring(0, 6).toUpperCase()} aberto com sucesso!',
    );
    Navigator.pop(context);
  }

  Future<void> _confirmDiscard() async {
    final discard = await showConfirmDialog(
      context,
      title: 'Descartar chamado?',
      message: 'As informações preenchidas serão perdidas.',
      confirmLabel: 'Descartar',
      destructive: true,
    );
    if (!discard || !mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<TicketController>().isSaving;

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Novo chamado')),
        body: SafeArea(
          child: ResponsiveCenter(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                children: [
                  const SectionTitle('O que está acontecendo?'),
                  TextFormField(
                    controller: _title,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: AppDecorations.input(
                      'Título',
                      Icons.title,
                      hint: 'Ex.: Impressora não imprime',
                    ),
                    validator: (v) => Validators.minLength(v, 5, field: 'Título'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _description,
                    minLines: 3,
                    maxLines: 6,
                    maxLength: 500,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => setState(() {}),
                    decoration: AppDecorations.input(
                      'Descrição',
                      Icons.notes,
                      hint: 'Conte o que aconteceu, desde quando, mensagens de erro...',
                    ),
                    validator: (v) =>
                        Validators.minLength(v, 10, field: 'Descrição'),
                  ),
                  const SectionTitle('Categoria'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in TicketCategory.values)
                        ChoiceChip(
                          showCheckmark: false,
                          avatar: Icon(c.icon, size: 18),
                          label: Text(c.label),
                          selected: _category == c,
                          onSelected: (_) => setState(() => _category = c),
                        ),
                    ],
                  ),
                  const SectionTitle('Prioridade'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in TicketPriority.values)
                        ChoiceChip(
                          showCheckmark: false,
                          avatar: Icon(p.icon, size: 18, color: p.color),
                          label: Text(p.label),
                          selected: _priority == p,
                          selectedColor: p.color.withValues(alpha: 0.2),
                          onSelected: (_) => setState(() => _priority = p),
                        ),
                    ],
                  ),
                  const SectionTitle('Onde você está?'),
                  TextFormField(
                    controller: _sector,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: AppDecorations.input(
                      'Setor / local',
                      Icons.apartment,
                      hint: 'Ex.: Financeiro - 2º andar',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    margin: EdgeInsets.zero,
                    child: SwitchListTile(
                      secondary: _loadingLocation
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      title: const Text('Anexar minha localização (GPS)'),
                      subtitle: Text(
                        _hasLocation
                            ? Formatters.coordinates(_latitude!, _longitude!)
                            : 'Ajuda o técnico a te encontrar',
                      ),
                      value: _hasLocation,
                      onChanged: _loadingLocation ? null : _toggleLocation,
                    ),
                  ),
                  if (_hasLocation) ...[
                    const SizedBox(height: 8),
                    LocationMap(latitude: _latitude!, longitude: _longitude!),
                  ],
                  const SectionTitle('Foto do problema (opcional)'),
                  if (_photoBytes != null)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            _photoBytes!,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton.filledTonal(
                            tooltip: 'Remover foto',
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() {
                              _photoBase64 = null;
                              _photoBytes = null;
                            }),
                          ),
                        ),
                      ],
                    )
                  else
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: _loadingPhoto ? null : _showPhotoOptions,
                      icon: _loadingPhoto
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add_a_photo_outlined),
                      label: const Text('Adicionar foto'),
                    ),
                  const SizedBox(height: 28),
                  LoadingButton(
                    label: 'Abrir chamado',
                    icon: Icons.send,
                    isLoading: isSaving,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
