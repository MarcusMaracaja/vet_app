import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vet_core/vet_core.dart';

import '../../state/vet_store.dart';
import '../../widgets/common_widgets.dart';

class AttachmentsScreen extends ConsumerStatefulWidget {
  const AttachmentsScreen({super.key});

  @override
  ConsumerState<AttachmentsScreen> createState() => _AttachmentsScreenState();
}

class _AttachmentsScreenState extends ConsumerState<AttachmentsScreen> {
  String? _patientFilter;
  AttachmentCategory? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vetStoreProvider);
    final filtered = state.attachments.where((a) {
      if (_patientFilter != null && a.patientId != _patientFilter) return false;
      if (_categoryFilter != null && a.category != _categoryFilter) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));

    // Agrupa pacientes que possuem >= 2 fotos para comparação rápida
    final comparablePatientIds = state.patients
        .where((p) =>
            state.attachments
                .where((a) => a.patientId == p.id && a.isImage)
                .length >=
            2)
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Anexos, Fotografias e Exames',
                subtitle:
                    '${state.attachments.length} arquivos vinculados aos pacientes • comparação cronológica de fotografias',
                actions: [
                  if (comparablePatientIds.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: () {
                        final targetPet = _patientFilter != null
                            ? state.patientById(_patientFilter!) ??
                                comparablePatientIds.first
                            : comparablePatientIds.first;
                        final photos = state
                            .attachmentsForPatient(targetPet.id)
                            .where((a) => a.isImage)
                            .toList();
                        if (photos.length >= 2) {
                          showPhotoCompareDialog(
                            context,
                            patientName: targetPet.name,
                            photos: photos,
                          );
                        }
                      },
                      icon: const Icon(Icons.compare_outlined, size: 18),
                      label: const Text('Comparar Fotos'),
                    ),
                  FilledButton.icon(
                    onPressed: () => showAddAttachmentDialog(
                      context,
                      ref,
                      preselectedPatientId: _patientFilter,
                    ),
                    icon: const Icon(Icons.upload_file_outlined, size: 18),
                    label: const Text('Enviar Arquivo'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: 240,
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: _patientFilter,
                      decoration: const InputDecoration(
                        labelText: 'Filtrar por paciente',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Todos os pacientes'),
                        ),
                        ...state.patients.map(
                          (p) => DropdownMenuItem<String?>(
                            value: p.id,
                            child: Text(p.name),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _patientFilter = v),
                    ),
                  ),
                  SizedBox(
                    width: 260,
                    child: DropdownButtonFormField<AttachmentCategory?>(
                      isExpanded: true,
                      initialValue: _categoryFilter,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                      ),
                      items: [
                        const DropdownMenuItem<AttachmentCategory?>(
                          value: null,
                          child: Text('Todas as categorias'),
                        ),
                        ...AttachmentCategory.values.map(
                          (c) => DropdownMenuItem<AttachmentCategory?>(
                            value: c,
                            child: Text(c.label),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _categoryFilter = v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateBox(
                  icon: Icons.folder_open_outlined,
                  title: 'Nenhum anexo encontrado',
                  subtitle:
                      'Envie fotografias clínicas, hemogramas, laudos ou radiografias vinculados ao paciente.',
                  action: FilledButton.icon(
                    onPressed: () => showAddAttachmentDialog(context, ref),
                    icon: const Icon(Icons.upload_file_outlined),
                    label: const Text('Enviar Primeiro Arquivo'),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  child: AttachmentGridView(
                    attachments: filtered,
                    showPatientName: true,
                  ),
                ),
        ),
      ],
    );
  }
}

class AttachmentGridView extends ConsumerWidget {
  const AttachmentGridView({
    super.key,
    required this.attachments,
    this.showPatientName = false,
  });

  final List<AttachmentItem> attachments;
  final bool showPatientName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vetStoreProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 1050
            ? 3
            : constraints.maxWidth >= 680
                ? 2
                : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: 285,
          ),
          itemCount: attachments.length,
          itemBuilder: (context, index) {
            final item = attachments[index];
            final pet = state.patientById(item.patientId);
            Uint8List? imageBytes;
            if (item.isImage &&
                item.dataBase64 != null &&
                item.dataBase64!.isNotEmpty) {
              try {
                imageBytes = base64Decode(item.dataBase64!);
              } catch (_) {}
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => _openAttachmentPreview(context, item, imageBytes),
                    child: Container(
                      height: 132,
                      width: double.infinity,
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      child: imageBytes != null
                          ? Image.memory(imageBytes, fit: BoxFit.cover)
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  item.isPdf
                                      ? Icons.picture_as_pdf_outlined
                                      : Icons.insert_drive_file_outlined,
                                  size: 40,
                                  color: item.isPdf
                                      ? VetColors.danger
                                      : VetColors.secondary,
                                ),
                                const SizedBox(height: 6),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    item.fileName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              StatusBadge(
                                label: item.category.label,
                                color: item.isImage
                                    ? VetColors.primary
                                    : VetColors.secondary,
                              ),
                              if (showPatientName && pet != null)
                                StatusBadge(
                                  label: pet.name,
                                  color: const Color(0xFF7C3AED),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.description.isEmpty
                                ? item.fileName
                                : item.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${VetFormatters.date(item.capturedAt)} • ${VetFormatters.fileSize(item.sizeBytes)}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: item.visibleToTutor
                                        ? 'Visível no App do Tutor'
                                        : 'Restrito ao Veterinário',
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      item.visibleToTutor
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 18,
                                      color: item.visibleToTutor
                                          ? VetColors.success
                                          : null,
                                    ),
                                    onPressed: () => ref
                                        .read(vetStoreProvider.notifier)
                                        .toggleAttachmentTutorVisibility(
                                            item.id),
                                  ),
                                  IconButton(
                                    tooltip: 'Excluir anexo',
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                    ),
                                    onPressed: () => ref
                                        .read(vetStoreProvider.notifier)
                                        .deleteAttachment(item.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openAttachmentPreview(
    BuildContext context,
    AttachmentItem item,
    Uint8List? imageBytes,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760, maxHeight: 680),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${item.category.label} • ${VetFormatters.dateTime(item.capturedAt)} • ${item.fileName}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(),
                if (imageBytes != null)
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: InteractiveViewer(
                        maxScale: 4,
                        child: Center(child: Image.memory(imageBytes)),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            item.isPdf
                                ? Icons.picture_as_pdf_outlined
                                : Icons.description_outlined,
                            size: 56,
                            color: VetColors.danger,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            item.fileName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tamanho: ${VetFormatters.fileSize(item.sizeBytes)} • Armazenado no repositório seguro do paciente.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(item.description),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showAddAttachmentDialog(
  BuildContext context,
  WidgetRef ref, {
  String? preselectedPatientId,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _AddAttachmentDialog(
      preselectedPatientId: preselectedPatientId,
    ),
  );
}

class _AddAttachmentDialog extends ConsumerStatefulWidget {
  const _AddAttachmentDialog({this.preselectedPatientId});
  final String? preselectedPatientId;

  @override
  ConsumerState<_AddAttachmentDialog> createState() =>
      _AddAttachmentDialogState();
}

class _AddAttachmentDialogState extends ConsumerState<_AddAttachmentDialog> {
  String? _patientId;
  AttachmentCategory _category = AttachmentCategory.photo;
  DateTime _capturedAt = DateTime.now();
  bool _visibleToTutor = true;
  String? _fileName;
  String _mimeType = 'image/png';
  int _sizeBytes = 0;
  String? _dataBase64;

  final _title = TextEditingController();
  final _description = TextEditingController();

  @override
  void initState() {
    super.initState();
    final patients = ref.read(vetStoreProvider).patients;
    _patientId = widget.preselectedPatientId ??
        (patients.isNotEmpty ? patients.first.id : null);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'webp', 'pdf'],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final ext = (file.extension ?? '').toLowerCase();
    final isPdf = ext == 'pdf';
    setState(() {
      _fileName = file.name;
      _sizeBytes = file.lengthSync() ?? bytes.length;
      _mimeType =
          isPdf ? 'application/pdf' : 'image/${ext == 'jpg' ? 'jpeg' : ext}';
      if (_title.text.trim().isEmpty) {
        _title.text = file.name.replaceAll(RegExp(r'\.[^.]+$'), '');
      }
      if (isPdf && _category == AttachmentCategory.photo) {
        _category = AttachmentCategory.labPdf;
      }
      if (bytes.length <= 1500000) {
        _dataBase64 = base64Encode(bytes);
      } else {
        _dataBase64 = null;
      }
    });
  }

  void _save() {
    if (_patientId == null || _title.text.trim().isEmpty) return;
    final notifier = ref.read(vetStoreProvider.notifier);
    final orgId = ref.read(vetStoreProvider).profile.organizationId;

    notifier.addAttachment(
      AttachmentItem(
        id: notifier.newId('att'),
        organizationId: orgId,
        patientId: _patientId!,
        category: _category,
        title: _title.text.trim(),
        description: _description.text.trim(),
        capturedAt: _capturedAt,
        fileName: _fileName ?? '${_title.text.trim()}.pdf',
        mimeType: _mimeType,
        sizeBytes: _sizeBytes == 0 ? 128000 : _sizeBytes,
        dataBase64: _dataBase64,
        visibleToTutor: _visibleToTutor,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final patients = ref.watch(vetStoreProvider).patients;
    return AlertDialog(
      title: const Text('Enviar Fotografia, Exame ou Documento'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _patientId,
                decoration: const InputDecoration(labelText: 'Paciente *'),
                items: patients
                    .map((p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(p.name),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _patientId = v),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(
                  _fileName == null
                      ? 'Selecionar imagem (PNG/JPG) ou PDF'
                      : '$_fileName (${VetFormatters.fileSize(_sizeBytes)})',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AttachmentCategory>(
                isExpanded: true,
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Categoria'),
                items: AttachmentCategory.values
                    .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c.label),
                        ))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _category = v ?? AttachmentCategory.photo),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Título *'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _description,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Descrição clínica do arquivo',
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _capturedAt,
                    firstDate: DateTime(2015),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() => _capturedAt = picked);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Data do registro / exame',
                    suffixIcon: Icon(Icons.calendar_today, size: 18),
                  ),
                  child: Text(VetFormatters.date(_capturedAt)),
                ),
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Liberar visualização no App do Tutor'),
                value: _visibleToTutor,
                onChanged: (v) => setState(() => _visibleToTutor = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Salvar Anexo'),
        ),
      ],
    );
  }
}

/// Comparador cronológico de fotografias clínicas (Seção 4.10):
/// suporta comparação lado a lado e modo slider interativo Antes / Depois.
Future<void> showPhotoCompareDialog(
  BuildContext context, {
  required String patientName,
  required List<AttachmentItem> photos,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _PhotoCompareDialog(
      patientName: patientName,
      photos: photos,
    ),
  );
}

class _PhotoCompareDialog extends StatefulWidget {
  const _PhotoCompareDialog({
    required this.patientName,
    required this.photos,
  });

  final String patientName;
  final List<AttachmentItem> photos;

  @override
  State<_PhotoCompareDialog> createState() => _PhotoCompareDialogState();
}

class _PhotoCompareDialogState extends State<_PhotoCompareDialog> {
  late List<AttachmentItem> _sorted;
  late AttachmentItem _before;
  late AttachmentItem _after;
  bool _sliderMode = false;
  double _split = 0.5;

  @override
  void initState() {
    super.initState();
    _sorted = [...widget.photos]
      ..sort((a, b) => a.capturedAt.compareTo(b.capturedAt));
    _before = _sorted.first;
    _after = _sorted.last;
  }

  Uint8List? _decode(AttachmentItem item) {
    if (item.dataBase64 == null || item.dataBase64!.isEmpty) return null;
    try {
      return base64Decode(item.dataBase64!);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final beforeBytes = _decode(_before);
    final afterBytes = _decode(_after);
    final diffDays = _after.capturedAt.difference(_before.capturedAt).inDays.abs();

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.compare_outlined, color: VetColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Comparação Fotográfica — ${widget.patientName}',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'Intervalo entre os registros: $diffDays dia(s)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.view_column_outlined, size: 17),
                        label: Text('Lado a Lado'),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.tune, size: 17),
                        label: Text('Slider'),
                      ),
                    ],
                    selected: {_sliderMode},
                    onSelectionChanged: (s) =>
                        setState(() => _sliderMode = s.first),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _before.id,
                      decoration: const InputDecoration(
                        labelText: 'Foto A (Anterior)',
                      ),
                      items: _sorted
                          .map((p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '${VetFormatters.date(p.capturedAt)} — ${p.title}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        setState(
                          () => _before =
                              _sorted.firstWhere((p) => p.id == id),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _after.id,
                      decoration: const InputDecoration(
                        labelText: 'Foto B (Posterior)',
                      ),
                      items: _sorted
                          .map((p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '${VetFormatters.date(p.capturedAt)} — ${p.title}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        setState(
                          () => _after =
                              _sorted.firstWhere((p) => p.id == id),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _sliderMode
                    ? Column(
                        children: [
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final w = constraints.maxWidth;
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      if (afterBytes != null)
                                        Image.memory(
                                          afterBytes,
                                          fit: BoxFit.contain,
                                        ),
                                      if (beforeBytes != null)
                                        ClipRect(
                                          clipper: _HorizontalSplitClipper(_split),
                                          child: Image.memory(
                                            beforeBytes,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      Positioned(
                                        left: (w * _split) - 1.5,
                                        top: 0,
                                        bottom: 0,
                                        child: Container(
                                          width: 3,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Positioned(
                                        left: 12,
                                        top: 12,
                                        child: StatusBadge(
                                          label:
                                              'Antes • ${VetFormatters.date(_before.capturedAt)}',
                                          color: VetColors.danger,
                                        ),
                                      ),
                                      Positioned(
                                        right: 12,
                                        top: 12,
                                        child: StatusBadge(
                                          label:
                                              'Depois • ${VetFormatters.date(_after.capturedAt)}',
                                          color: VetColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          Slider(
                            value: _split,
                            onChanged: (v) => setState(() => _split = v),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _ComparePhotoCard(
                              label: 'Antes',
                              badgeColor: VetColors.danger,
                              item: _before,
                              bytes: beforeBytes,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _ComparePhotoCard(
                              label: 'Depois',
                              badgeColor: VetColors.success,
                              item: _after,
                              bytes: afterBytes,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComparePhotoCard extends StatelessWidget {
  const _ComparePhotoCard({
    required this.label,
    required this.badgeColor,
    required this.item,
    required this.bytes,
  });

  final String label;
  final Color badgeColor;
  final AttachmentItem item;
  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusBadge(label: label, color: badgeColor),
                Text(
                  VetFormatters.date(item.capturedAt),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.black.withValues(alpha: 0.04),
              child: bytes != null
                  ? InteractiveViewer(
                      maxScale: 4,
                      child: Image.memory(bytes!, fit: BoxFit.contain),
                    )
                  : const Center(child: Icon(Icons.image_not_supported)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.description.isNotEmpty)
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HorizontalSplitClipper extends CustomClipper<Rect> {
  _HorizontalSplitClipper(this.fraction);
  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_HorizontalSplitClipper oldClipper) =>
      oldClipper.fraction != fraction;
}
