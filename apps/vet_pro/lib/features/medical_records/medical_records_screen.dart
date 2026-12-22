import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';
import 'package:vet_core/vet_core.dart';

import '../../state/vet_store.dart';
import '../../widgets/common_widgets.dart';

class MedicalRecordsScreen extends ConsumerStatefulWidget {
  const MedicalRecordsScreen({
    super.key,
    required this.onNewRecord,
    required this.onOpenRecord,
  });

  final void Function({String? patientId}) onNewRecord;
  final void Function(String recordId) onOpenRecord;

  @override
  ConsumerState<MedicalRecordsScreen> createState() =>
      _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends ConsumerState<MedicalRecordsScreen> {
  String _query = '';
  RecordStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vetStoreProvider);
    final q = _query.trim().toLowerCase();

    final list = state.medicalRecords.where((r) {
      if (_statusFilter != null && r.status != _statusFilter) return false;
      if (q.isEmpty) return true;
      final pet = state.patientById(r.patientId)?.name.toLowerCase() ?? '';
      final tutor = state.tutorById(r.tutorId)?.fullName.toLowerCase() ?? '';
      return pet.contains(q) ||
          tutor.contains(q) ||
          r.headline.toLowerCase().contains(q) ||
          r.chiefComplaint.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) => b.attendedAt.compareTo(a.attendedAt));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Prontuários Eletrônicos',
                subtitle:
                    '${state.medicalRecords.length} atendimentos com trilha imutável de revisões e exportação PDF',
                actions: [
                  FilledButton.icon(
                    onPressed: () => widget.onNewRecord(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Nova Consulta'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText:
                            'Buscar por paciente, tutor, queixa ou diagnóstico...',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Todos'),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  FilterChip(
                    label: const Text('Rascunhos'),
                    selected: _statusFilter == RecordStatus.draft,
                    onSelected: (_) => setState(() => _statusFilter =
                        _statusFilter == RecordStatus.draft
                            ? null
                            : RecordStatus.draft),
                  ),
                  FilterChip(
                    label: const Text('Finalizados'),
                    selected: _statusFilter == RecordStatus.finalized,
                    onSelected: (_) => setState(() => _statusFilter =
                        _statusFilter == RecordStatus.finalized
                            ? null
                            : RecordStatus.finalized),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? EmptyStateBox(
                  icon: Icons.assignment_outlined,
                  title: 'Nenhum prontuário encontrado',
                  subtitle:
                      'Inicie um atendimento para registrar anamnese, exame físico, diagnóstico e prescrições.',
                  action: FilledButton.icon(
                    onPressed: () => widget.onNewRecord(),
                    icon: const Icon(Icons.add),
                    label: const Text('Iniciar Consulta'),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final r = list[index];
                    final pet = state.patientById(r.patientId);
                    final tutor = state.tutorById(r.tutorId);
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => widget.onOpenRecord(r.id),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (pet != null)
                                    PatientAvatar(patient: pet, radius: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            Text(
                                              pet?.name ?? 'Paciente',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 15.5,
                                              ),
                                            ),
                                            StatusBadge(
                                              label: r.status ==
                                                      RecordStatus.draft
                                                  ? 'Rascunho'
                                                  : 'Finalizado • v${r.version}',
                                              color: r.status ==
                                                      RecordStatus.draft
                                                  ? VetColors.warning
                                                  : VetColors.primary,
                                            ),
                                            StatusBadge(
                                              label: r.modality.label,
                                              color: VetColors.secondary,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${VetFormatters.dateTime(r.attendedAt)} • Tutor: ${tutor?.fullName ?? '—'} • ${r.veterinarianName} (${r.veterinarianCrmv})',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                r.headline,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (r.treatmentPlan.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  r.treatmentPlan,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (r.weightKg != null)
                                    StatusBadge(
                                      label:
                                          'Peso: ${VetFormatters.weight(r.weightKg)}',
                                      color: VetColors.primary,
                                    ),
                                  if (r.temperatureC != null)
                                    StatusBadge(
                                      label: 'Temp: ${r.temperatureC} °C',
                                      color: VetColors.secondary,
                                    ),
                                  if (r.prescriptions.isNotEmpty)
                                    StatusBadge(
                                      label:
                                          '${r.prescriptions.length} medicamento(s)',
                                      color: const Color(0xFF7C3AED),
                                    ),
                                  if (r.revisions.isNotEmpty)
                                    StatusBadge(
                                      label:
                                          '${r.revisions.length} revisão(ões)',
                                      color: VetColors.warning,
                                      icon: Icons.history,
                                    ),
                                  if (r.visibleToTutor)
                                    const StatusBadge(
                                      label: 'Liberado ao Tutor',
                                      color: VetColors.success,
                                      icon: Icons.visibility_outlined,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class MedicalRecordEditorScreen extends ConsumerStatefulWidget {
  const MedicalRecordEditorScreen({
    super.key,
    this.recordId,
    this.preselectedPatientId,
    required this.onClose,
  });

  final String? recordId;
  final String? preselectedPatientId;
  final VoidCallback onClose;

  @override
  ConsumerState<MedicalRecordEditorScreen> createState() =>
      _MedicalRecordEditorScreenState();
}

class _MedicalRecordEditorScreenState
    extends ConsumerState<MedicalRecordEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  MedicalRecord? _existing;

  String? _patientId;
  DateTime _attendedAt = DateTime.now();
  AttendanceModality _modality = AttendanceModality.homeVisit;
  RecordStatus _status = RecordStatus.finalized;
  bool _visibleToTutor = true;
  bool _followUpNeeded = false;
  DateTime? _followUpDate;
  late List<PrescriptionItem> _prescriptions;

  // Anamnese
  late final TextEditingController _chiefComplaint;
  late final TextEditingController _hpi;
  late final TextEditingController _pastHistory;
  late final TextEditingController _diet;
  late final TextEditingController _vaccNotes;
  late final TextEditingController _dewormNotes;
  late final TextEditingController _ectoNotes;
  late final TextEditingController _extraAnamnesis;

  // Exame físico
  late final TextEditingController _weight;
  late final TextEditingController _hr;
  late final TextEditingController _rr;
  late final TextEditingController _temp;
  late final TextEditingController _tpc;
  late final TextEditingController _mucous;
  late final TextEditingController _hydration;
  late final TextEditingController _lymph;
  late final TextEditingController _abdomen;
  late final TextEditingController _derm;
  late final TextEditingController _musculo;
  late final TextEditingController _otherExam;

  // Avaliação clínica
  late final TextEditingController _suspected;
  late final TextEditingController _confirmed;
  late final TextEditingController _differential;
  late final TextEditingController _examInterp;

  // Conduta
  late final TextEditingController _treatment;
  late final TextEditingController _recommendations;
  late final TextEditingController _examRequests;

  @override
  void initState() {
    super.initState();
    final state = ref.read(vetStoreProvider);
    _existing = widget.recordId != null
        ? state.recordById(widget.recordId!)
        : null;

    final r = _existing;
    _patientId = r?.patientId ??
        widget.preselectedPatientId ??
        (state.patients.isNotEmpty ? state.patients.first.id : null);
    final selectedPet =
        _patientId != null ? state.patientById(_patientId!) : null;

    _attendedAt = r?.attendedAt ?? DateTime.now();
    _modality = r?.modality ?? AttendanceModality.homeVisit;
    _status = r?.status ?? RecordStatus.finalized;
    _visibleToTutor = r?.visibleToTutor ?? true;
    _followUpNeeded = r?.followUpNeeded ?? false;
    _followUpDate = r?.followUpDate;
    _prescriptions = [...(r?.prescriptions ?? const <PrescriptionItem>[])];

    _chiefComplaint = TextEditingController(text: r?.chiefComplaint ?? '');
    _hpi = TextEditingController(text: r?.historyPresentIllness ?? '');
    _pastHistory = TextEditingController(text: r?.pastMedicalHistory ?? '');
    _diet = TextEditingController(
      text: r?.dietNotes ?? selectedPet?.dietInfo ?? '',
    );
    _vaccNotes = TextEditingController(text: r?.vaccinationNotes ?? '');
    _dewormNotes = TextEditingController(text: r?.dewormingNotes ?? '');
    _ectoNotes = TextEditingController(text: r?.ectoparasiteNotes ?? '');
    _extraAnamnesis = TextEditingController(text: r?.additionalAnamnesis ?? '');

    _weight = TextEditingController(
      text: (r?.weightKg ?? selectedPet?.weightKg)?.toString() ?? '',
    );
    _hr = TextEditingController(text: r?.heartRateBpm?.toString() ?? '');
    _rr = TextEditingController(text: r?.respiratoryRateMpm?.toString() ?? '');
    _temp = TextEditingController(text: r?.temperatureC?.toString() ?? '');
    _tpc = TextEditingController(text: r?.capillaryRefillSec?.toString() ?? '');
    _mucous = TextEditingController(text: r?.mucousMembranes ?? '');
    _hydration = TextEditingController(text: r?.hydrationStatus ?? '');
    _lymph = TextEditingController(text: r?.lymphNodes ?? '');
    _abdomen = TextEditingController(text: r?.abdominalExam ?? '');
    _derm = TextEditingController(text: r?.dermatologicalExam ?? '');
    _musculo = TextEditingController(text: r?.musculoskeletalExam ?? '');
    _otherExam = TextEditingController(text: r?.otherPhysicalExam ?? '');

    _suspected = TextEditingController(text: r?.suspectedDiagnoses ?? '');
    _confirmed = TextEditingController(text: r?.confirmedDiagnoses ?? '');
    _differential = TextEditingController(text: r?.differentialDiagnoses ?? '');
    _examInterp = TextEditingController(text: r?.examInterpretation ?? '');

    _treatment = TextEditingController(text: r?.treatmentPlan ?? '');
    _recommendations = TextEditingController(text: r?.recommendations ?? '');
    _examRequests = TextEditingController(text: r?.examRequests ?? '');
  }

  @override
  void dispose() {
    for (final c in [
      _chiefComplaint,
      _hpi,
      _pastHistory,
      _diet,
      _vaccNotes,
      _dewormNotes,
      _ectoNotes,
      _extraAnamnesis,
      _weight,
      _hr,
      _rr,
      _temp,
      _tpc,
      _mucous,
      _hydration,
      _lymph,
      _abdomen,
      _derm,
      _musculo,
      _otherExam,
      _suspected,
      _confirmed,
      _differential,
      _examInterp,
      _treatment,
      _recommendations,
      _examRequests,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  MedicalRecord _buildRecordFromForm() {
    final state = ref.read(vetStoreProvider);
    final notifier = ref.read(vetStoreProvider.notifier);
    final patient = state.patientById(_patientId!)!;
    final profile = state.profile;

    double? parseDouble(TextEditingController c) =>
        double.tryParse(c.text.trim().replaceAll(',', '.'));
    int? parseInt(TextEditingController c) => int.tryParse(c.text.trim());

    return MedicalRecord(
      id: _existing?.id ?? notifier.newId('rec'),
      organizationId: profile.organizationId,
      patientId: patient.id,
      tutorId: patient.tutorId,
      attendedAt: _attendedAt,
      veterinarianName: _existing?.veterinarianName ?? profile.fullName,
      veterinarianCrmv: _existing?.veterinarianCrmv ?? profile.crmvFormatted,
      modality: _modality,
      status: _status,
      chiefComplaint: _chiefComplaint.text.trim(),
      historyPresentIllness: _hpi.text.trim(),
      pastMedicalHistory: _pastHistory.text.trim(),
      dietNotes: _diet.text.trim(),
      vaccinationNotes: _vaccNotes.text.trim(),
      dewormingNotes: _dewormNotes.text.trim(),
      ectoparasiteNotes: _ectoNotes.text.trim(),
      additionalAnamnesis: _extraAnamnesis.text.trim(),
      weightKg: parseDouble(_weight),
      heartRateBpm: parseInt(_hr),
      respiratoryRateMpm: parseInt(_rr),
      temperatureC: parseDouble(_temp),
      capillaryRefillSec: parseDouble(_tpc),
      mucousMembranes: _mucous.text.trim(),
      hydrationStatus: _hydration.text.trim(),
      lymphNodes: _lymph.text.trim(),
      abdominalExam: _abdomen.text.trim(),
      dermatologicalExam: _derm.text.trim(),
      musculoskeletalExam: _musculo.text.trim(),
      otherPhysicalExam: _otherExam.text.trim(),
      suspectedDiagnoses: _suspected.text.trim(),
      confirmedDiagnoses: _confirmed.text.trim(),
      differentialDiagnoses: _differential.text.trim(),
      examInterpretation: _examInterp.text.trim(),
      treatmentPlan: _treatment.text.trim(),
      prescriptions: _prescriptions,
      recommendations: _recommendations.text.trim(),
      examRequests: _examRequests.text.trim(),
      followUpNeeded: _followUpNeeded,
      followUpDate: _followUpNeeded ? _followUpDate : null,
      version: _existing?.version ?? 1,
      visibleToTutor: _visibleToTutor,
      revisions: _existing?.revisions ?? const [],
      createdAt: _existing?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  Future<void> _save({required RecordStatus targetStatus}) async {
    if (!_formKey.currentState!.validate() || _patientId == null) return;
    _status = targetStatus;

    String? revisionReason;
    if (_existing != null && _existing!.status == RecordStatus.finalized) {
      revisionReason = await _askRevisionReason();
      if (revisionReason == null) return;
    }

    final record = _buildRecordFromForm();
    ref
        .read(vetStoreProvider.notifier)
        .saveMedicalRecord(record, revisionReason: revisionReason);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _existing != null && _existing!.status == RecordStatus.finalized
              ? 'Nova revisão (v${_existing!.version + 1}) salva com histórico preservado.'
              : 'Prontuário salvo com sucesso.',
        ),
      ),
    );
    widget.onClose();
  }

  Future<String?> _askRevisionReason() async {
    final ctrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edição Controlada de Prontuário'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Este prontuário já foi finalizado (v${_existing!.version}). A versão anterior será preservada integralmente na trilha de auditoria.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 3,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Motivo da revisão / adendo *',
                  hintText:
                      'Ex.: Inclusão de resultado de hemograma e ajuste de dose',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.of(context).pop(ctrl.text.trim());
            },
            child: const Text('Registrar Nova Revisão'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return result;
  }

  Future<void> _exportPdf() async {
    if (_patientId == null) return;
    final state = ref.read(vetStoreProvider);
    final pet = state.patientById(_patientId!);
    if (pet == null) return;
    final tutor = state.tutorById(pet.tutorId);
    if (tutor == null) return;
    final record = _buildRecordFromForm();

    await Printing.layoutPdf(
      name: 'prontuario_${pet.name.toLowerCase()}_v${record.version}.pdf',
      onLayout: (_) => VetPdfService.buildMedicalRecordPdf(
        vet: state.profile,
        tutor: tutor,
        patient: pet,
        record: record,
      ),
    );
  }

  Future<void> _addPrescriptionDialog() async {
    final med = TextEditingController();
    final dose = TextEditingController();
    final route = TextEditingController(text: 'Oral (VO)');
    final freq = TextEditingController();
    final dur = TextEditingController();
    final notes = TextEditingController();

    final item = await showDialog<PrescriptionItem>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Medicamento Prescrito'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: med,
                  decoration: const InputDecoration(
                    labelText: 'Medicamento / Princípio ativo *',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: dose,
                        decoration: const InputDecoration(
                          labelText: 'Dosagem *',
                          hintText: 'Ex: 1 comp (16 mg)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: route,
                        decoration: const InputDecoration(
                          labelText: 'Via de administração',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: freq,
                        decoration: const InputDecoration(
                          labelText: 'Frequência',
                          hintText: 'Ex: A cada 12h (BID)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: dur,
                        decoration: const InputDecoration(
                          labelText: 'Duração',
                          hintText: 'Ex: 10 dias',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notes,
                  decoration: const InputDecoration(
                    labelText: 'Observações de uso',
                  ),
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
            onPressed: () {
              if (med.text.trim().isEmpty || dose.text.trim().isEmpty) return;
              Navigator.of(context).pop(
                PrescriptionItem(
                  medication: med.text.trim(),
                  dosage: dose.text.trim(),
                  route: route.text.trim(),
                  frequency: freq.text.trim(),
                  duration: dur.text.trim(),
                  notes: notes.text.trim(),
                ),
              );
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );

    for (final c in [med, dose, route, freq, dur, notes]) {
      c.dispose();
    }

    if (item != null) {
      setState(() => _prescriptions = [..._prescriptions, item]);
    }
  }

  void _showRevisionsDialog() {
    final revs = _existing?.revisions ?? const [];
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Histórico de Revisões (Atual: v${_existing?.version ?? 1})'),
        content: SizedBox(
          width: 560,
          child: revs.isEmpty
              ? const Text('Nenhuma revisão anterior registrada.')
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: revs.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, index) {
                    final rev = revs[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            StatusBadge(
                              label: 'Versão v${rev.versionNumber} (preservada)',
                              color: VetColors.secondary,
                            ),
                            Text(
                              VetFormatters.dateTime(rev.editedAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Autor: ${rev.editedByName} (${rev.editedByCrmv})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Motivo: ${rev.reason}'),
                        const SizedBox(height: 4),
                        Text(
                          rev.previousSummary,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    );
                  },
                ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vetStoreProvider);
    final selectedPet =
        _patientId != null ? state.patientById(_patientId!) : null;
    final selectedTutor =
        selectedPet != null ? state.tutorById(selectedPet.tutorId) : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Row(
            children: [
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _existing == null
                          ? 'Novo Prontuário Eletrônico'
                          : 'Prontuário • ${selectedPet?.name ?? ''} (v${_existing!.version})',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${state.profile.fullName} • ${state.profile.crmvFormatted}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_existing != null && _existing!.revisions.isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: _showRevisionsDialog,
                      icon: const Icon(Icons.history, size: 17),
                      label: Text('Revisões (${_existing!.revisions.length})'),
                    ),
                  OutlinedButton.icon(
                    onPressed: _exportPdf,
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                    label: const Text('PDF'),
                  ),
                  if (_existing == null ||
                      _existing!.status == RecordStatus.draft)
                    OutlinedButton(
                      onPressed: () => _save(targetStatus: RecordStatus.draft),
                      child: const Text('Salvar Rascunho'),
                    ),
                  FilledButton.icon(
                    onPressed: () =>
                        _save(targetStatus: RecordStatus.finalized),
                    icon: const Icon(Icons.check_circle_outline, size: 17),
                    label: Text(
                      _existing != null &&
                              _existing!.status == RecordStatus.finalized
                          ? 'Salvar Revisão (v${_existing!.version + 1})'
                          : 'Finalizar Prontuário',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. IDENTIFICAÇÃO
                  _SectionCard(
                    number: '1',
                    title: 'Identificação do Atendimento',
                    icon: Icons.badge_outlined,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _patientId,
                                decoration: const InputDecoration(
                                  labelText: 'Paciente *',
                                ),
                                items: state.patients
                                    .map((p) => DropdownMenuItem(
                                          value: p.id,
                                          child: Text(
                                            '${p.name} (${p.species.shortLabel} — ${state.tutorById(p.tutorId)?.fullName ?? ''})',
                                          ),
                                        ))
                                    .toList(),
                                onChanged: _existing == null
                                    ? (v) => setState(() => _patientId = v)
                                    : null,
                                validator: (v) =>
                                    v == null ? 'Selecione o paciente' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<AttendanceModality>(
                                isExpanded: true,
                                initialValue: _modality,
                                decoration: const InputDecoration(
                                  labelText: 'Modalidade',
                                ),
                                items: AttendanceModality.values
                                    .map((m) => DropdownMenuItem(
                                          value: m,
                                          child: Text(m.label),
                                        ))
                                    .toList(),
                                onChanged: (v) => setState(() => _modality =
                                    v ?? AttendanceModality.homeVisit),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (selectedTutor != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: VetColors.primary.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Tutor: ${selectedTutor.fullName} • ${selectedTutor.whatsapp} • Endereço: ${selectedTutor.fullAddress}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Disponibilizar resumo deste atendimento no App do Tutor',
                          ),
                          subtitle: const Text(
                            'O tutor terá visualização somente-leitura, sem editar o prontuário.',
                          ),
                          value: _visibleToTutor,
                          onChanged: (v) =>
                              setState(() => _visibleToTutor = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. ANAMNESE
                  _SectionCard(
                    number: '2',
                    title: 'Anamnese',
                    icon: Icons.chat_bubble_outline,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _chiefComplaint,
                          decoration: const InputDecoration(
                            labelText: 'Queixa principal *',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Informe a queixa principal'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _hpi,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Histórico da doença atual (HDA)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _pastHistory,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Histórico clínico anterior',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _diet,
                                decoration: const InputDecoration(
                                  labelText: 'Alimentação',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _vaccNotes,
                                decoration: const InputDecoration(
                                  labelText: 'Situação vacinal',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _dewormNotes,
                                decoration: const InputDecoration(
                                  labelText: 'Vermifugação',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _ectoNotes,
                                decoration: const InputDecoration(
                                  labelText: 'Controle de ectoparasitas',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _extraAnamnesis,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Informações complementares',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. EXAME FÍSICO
                  _SectionCard(
                    number: '3',
                    title: 'Exame Físico e Parâmetros Vitais',
                    icon: Icons.monitor_heart_outlined,
                    child: Column(
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _VitalField(
                              controller: _weight,
                              label: 'Peso (kg)',
                              hint: 'Ex: 12.4',
                            ),
                            _VitalField(
                              controller: _temp,
                              label: 'Temp. (°C)',
                              hint: 'Ex: 38.5',
                            ),
                            _VitalField(
                              controller: _hr,
                              label: 'FC (bpm)',
                              hint: 'Ex: 96',
                            ),
                            _VitalField(
                              controller: _rr,
                              label: 'FR (mpm)',
                              hint: 'Ex: 24',
                            ),
                            _VitalField(
                              controller: _tpc,
                              label: 'TPC (seg)',
                              hint: 'Ex: 1.5',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _mucous,
                                decoration: const InputDecoration(
                                  labelText: 'Coloração de mucosas',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _hydration,
                                decoration: const InputDecoration(
                                  labelText: 'Hidratação',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _lymph,
                                decoration: const InputDecoration(
                                  labelText: 'Linfonodos',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _abdomen,
                                decoration: const InputDecoration(
                                  labelText: 'Avaliação abdominal',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _derm,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Avaliação dermatológica',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _musculo,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Avaliação musculoesquelética',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _otherExam,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Outros parâmetros e observações',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. AVALIAÇÃO CLÍNICA
                  _SectionCard(
                    number: '4',
                    title: 'Avaliação Clínica',
                    icon: Icons.biotech_outlined,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _suspected,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Suspeitas diagnósticas',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _confirmed,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Diagnóstico estabelecido',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _differential,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Diagnósticos diferenciais',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _examInterp,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Interpretação de exames',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 5. CONDUTA & PRESCRIÇÃO
                  _SectionCard(
                    number: '5',
                    title: 'Conduta, Prescrições e Retorno',
                    icon: Icons.medication_liquid_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _treatment,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Tratamento instituído',
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Medicamentos Prescritos (${_prescriptions.length})',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: _addPrescriptionDialog,
                              icon: const Icon(Icons.add, size: 17),
                              label: const Text('Adicionar Medicamento'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_prescriptions.isEmpty)
                          Text(
                            'Nenhum medicamento adicionado à prescrição.',
                            style: Theme.of(context).textTheme.bodySmall,
                          )
                        else
                          ..._prescriptions.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final p = entry.value;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                dense: true,
                                title: Text(
                                  '${p.medication} — ${p.dosage}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  'Via: ${p.route} • ${p.frequency} • Duração: ${p.duration}${p.notes.isNotEmpty ? '\n${p.notes}' : ''}',
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      size: 19),
                                  onPressed: () => setState(() {
                                    _prescriptions = [..._prescriptions]
                                      ..removeAt(idx);
                                  }),
                                ),
                              ),
                            );
                          }),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _recommendations,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Recomendações ao tutor',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _examRequests,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Solicitação de exames',
                          ),
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Programar retorno / acompanhamento'),
                          value: _followUpNeeded,
                          onChanged: (v) => setState(() {
                            _followUpNeeded = v;
                            _followUpDate ??=
                                DateTime.now().add(const Duration(days: 14));
                          }),
                        ),
                        if (_followUpNeeded)
                          OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _followUpDate ??
                                    DateTime.now()
                                        .add(const Duration(days: 14)),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 365 * 2)),
                              );
                              if (picked != null) {
                                setState(() => _followUpDate = picked);
                              }
                            },
                            icon: const Icon(Icons.event, size: 18),
                            label: Text(
                              'Data do retorno: ${VetFormatters.date(_followUpDate)}',
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.number,
    required this.title,
    required this.icon,
    required this.child,
  });

  final String number;
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: VetColors.primary.withValues(alpha: 0.14),
                  foregroundColor: VetColors.primary,
                  child: Text(
                    number,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(icon, size: 20, color: VetColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            child,
          ],
        ),
      ),
    );
  }
}

class _VitalField extends StatelessWidget {
  const _VitalField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  final TextEditingController controller;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 135,
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}
