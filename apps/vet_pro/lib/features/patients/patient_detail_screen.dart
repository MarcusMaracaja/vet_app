import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vet_core/vet_core.dart';

import '../../state/vet_store.dart';
import '../../widgets/common_widgets.dart';
import '../attachments/attachments_screen.dart';
import 'patients_screen.dart';

class PatientDetailScreen extends ConsumerStatefulWidget {
  const PatientDetailScreen({
    super.key,
    required this.patientId,
    required this.onBack,
    required this.onNewRecord,
    required this.onOpenRecord,
  });

  final String patientId;
  final VoidCallback onBack;
  final void Function(String patientId) onNewRecord;
  final void Function(String recordId) onOpenRecord;

  @override
  ConsumerState<PatientDetailScreen> createState() =>
      _PatientDetailScreenState();
}

class _PatientDetailScreenState extends ConsumerState<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  TimelineEventType? _timelineFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vetStoreProvider);
    final patient = state.patientById(widget.patientId);

    if (patient == null) {
      return EmptyStateBox(
        icon: Icons.pets_outlined,
        title: 'Paciente não encontrado',
        subtitle: 'O cadastro solicitado não está disponível.',
        action: OutlinedButton(
          onPressed: widget.onBack,
          child: const Text('Voltar para Pacientes'),
        ),
      );
    }

    final tutor = state.tutorById(patient.tutorId);
    final records = state.recordsForPatient(patient.id);
    final attachments = state.attachmentsForPatient(patient.id);
    final photoAttachments = attachments.where((a) => a.isImage).toList();
    final vaccines = state.vaccinationsForPatient(patient.id);
    final parasites = state.parasitesForPatient(patient.id);
    final allTimeline = state.timelineForPatient(patient.id);
    final filteredTimeline = _timelineFilter == null
        ? allTimeline
        : allTimeline.where((e) => e.type == _timelineFilter).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Voltar',
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                  PatientAvatar(patient: patient, radius: 26),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              patient.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            StatusBadge(
                              label: patient.species.label,
                              color: VetColors.primary,
                            ),
                            StatusBadge(
                              label: patient.ageDisplay,
                              color: VetColors.secondary,
                            ),
                            StatusBadge(
                              label: VetFormatters.weight(patient.weightKg),
                              color: const Color(0xFF7C3AED),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${patient.breed.isEmpty ? 'SRD' : patient.breed} • ${patient.sex.label} • ${patient.reproductiveStatus.label} • Tutor: ${tutor?.fullName ?? '—'}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => showPatientFormDialog(
                          context,
                          ref,
                          existing: patient,
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 17),
                        label: const Text('Editar Ficha'),
                      ),
                      FilledButton.icon(
                        onPressed: () => widget.onNewRecord(patient.id),
                        icon: const Icon(Icons.medical_services_outlined,
                            size: 17),
                        label: const Text('Nova Consulta'),
                      ),
                    ],
                  ),
                ],
              ),
              if (patient.hasClinicalAlerts) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VetColors.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: VetColors.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (patient.allergies.isNotEmpty)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: VetColors.danger, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Alergias: ${patient.allergies}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: VetColors.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (patient.preexistingConditions.isNotEmpty) ...[
                        if (patient.allergies.isNotEmpty)
                          const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.health_and_safety_outlined,
                                color: VetColors.warning, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Doenças preexistentes: ${patient.preexistingConditions}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: 'Linha do Tempo (${allTimeline.length})'),
                  Tab(text: 'Prontuários (${records.length})'),
                  Tab(text: 'Anexos e Fotos (${attachments.length})'),
                  const Tab(text: 'Ficha & Preventivos'),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // ABA 1: LINHA DO TEMPO (SEÇÃO 4.5)
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('Todos os eventos'),
                            selected: _timelineFilter == null,
                            onSelected: (_) =>
                                setState(() => _timelineFilter = null),
                          ),
                          const SizedBox(width: 8),
                          ...TimelineEventType.values.map(
                            (type) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(type.label),
                                selected: _timelineFilter == type,
                                onSelected: (_) => setState(() {
                                  _timelineFilter =
                                      _timelineFilter == type ? null : type;
                                }),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: filteredTimeline.isEmpty
                        ? const EmptyStateBox(
                            icon: Icons.timeline,
                            title: 'Sem registros neste filtro',
                            subtitle:
                                'Todos os atendimentos, vacinas, exames e fotos aparecem automaticamente aqui.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                            itemCount: filteredTimeline.length,
                            itemBuilder: (context, index) {
                              final event = filteredTimeline[index];
                              final isLast =
                                  index == filteredTimeline.length - 1;
                              return _TimelineRow(
                                event: event,
                                isLast: isLast,
                                onTap: () {
                                  if (event.type ==
                                          TimelineEventType.consultation &&
                                      event.referenceId != null) {
                                    widget.onOpenRecord(event.referenceId!);
                                  } else if (event.type ==
                                      TimelineEventType.attachment) {
                                    _tabController.animateTo(2);
                                  }
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),

              // ABA 2: PRONTUÁRIOS
              records.isEmpty
                  ? EmptyStateBox(
                      icon: Icons.assignment_outlined,
                      title: 'Nenhum prontuário registrado',
                      subtitle:
                          'Inicie uma consulta para preencher anamnese, exame físico, diagnóstico e prescrição.',
                      action: FilledButton.icon(
                        onPressed: () => widget.onNewRecord(patient.id),
                        icon: const Icon(Icons.add),
                        label: const Text('Iniciar Consulta'),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: records.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final r = records[index];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    r.headline,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusBadge(
                                  label: r.status == RecordStatus.draft
                                      ? 'Rascunho'
                                      : 'Finalizado • v${r.version}',
                                  color: r.status == RecordStatus.draft
                                      ? VetColors.warning
                                      : VetColors.primary,
                                ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  '${VetFormatters.dateTime(r.attendedAt)} • ${r.modality.label} • ${r.veterinarianName} (${r.veterinarianCrmv})',
                                ),
                                if (r.treatmentPlan.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Conduta: ${r.treatmentPlan}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                                if (r.revisions.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  StatusBadge(
                                    label:
                                        '${r.revisions.length} revisão(ões) preservada(s)',
                                    color: VetColors.secondary,
                                    icon: Icons.history,
                                  ),
                                ],
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => widget.onOpenRecord(r.id),
                          ),
                        );
                      },
                    ),

              // ABA 3: ANEXOS & COMPARAÇÃO DE FOTOS
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () => showAddAttachmentDialog(
                            context,
                            ref,
                            preselectedPatientId: patient.id,
                          ),
                          icon: const Icon(Icons.upload_file_outlined, size: 18),
                          label: const Text('Enviar Foto ou Exame'),
                        ),
                        if (photoAttachments.length >= 2)
                          OutlinedButton.icon(
                            onPressed: () => showPhotoCompareDialog(
                              context,
                              patientName: patient.name,
                              photos: photoAttachments,
                            ),
                            icon: const Icon(Icons.compare_outlined, size: 18),
                            label: Text(
                              'Comparar Fotos por Data (${photoAttachments.length})',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (attachments.isEmpty)
                      const EmptyStateBox(
                        icon: Icons.attach_file,
                        title: 'Nenhum anexo cadastrado',
                        subtitle:
                            'Envie fotografias de lesões, hemogramas, laudos ou exames em PDF.',
                      )
                    else
                      AttachmentGridView(attachments: attachments),
                  ],
                ),
              ),

              // ABA 4: FICHA COMPLETA + PREVENTIVOS
              SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dados Clínicos e Identificação',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const Divider(height: 20),
                            _InfoLine('Microchip', patient.microchipNumber),
                            _InfoLine('Cor / Pelagem', patient.coatColor),
                            _InfoLine('Alimentação', patient.dietInfo),
                            _InfoLine(
                              'Condições clínicas',
                              patient.clinicalConditions,
                            ),
                            _InfoLine('Observações', patient.generalNotes),
                            if (tutor != null) ...[
                              const Divider(height: 20),
                              _InfoLine('Tutor', tutor.fullName),
                              _InfoLine('WhatsApp', tutor.whatsapp),
                              _InfoLine(
                                'Endereço domiciliar',
                                tutor.fullAddress,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Carteira de Vacinação (${vaccines.length})',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                            if (vaccines.isEmpty)
                              const Text('Nenhuma vacina registrada ainda.')
                            else
                              ...vaccines.map(
                                (v) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    Icons.vaccines_outlined,
                                    color: v.isOverdue
                                        ? VetColors.danger
                                        : VetColors.primary,
                                  ),
                                  title: Text(
                                    '${v.vaccineName} (${v.doseLabel})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Aplicada: ${VetFormatters.date(v.appliedAt)} • Fab: ${v.manufacturer} • Lote: ${v.batchNumber}',
                                  ),
                                  trailing: v.nextDueAt != null
                                      ? StatusBadge(
                                          label:
                                              'Próx: ${VetFormatters.date(v.nextDueAt)}',
                                          color: v.isOverdue
                                              ? VetColors.danger
                                              : (v.isDueSoon
                                                  ? VetColors.warning
                                                  : VetColors.success),
                                        )
                                      : null,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Controle Parasitário — Endo e Ectoparasitas (${parasites.length})',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                            if (parasites.isEmpty)
                              const Text('Nenhum controle parasitário registrado.')
                            else
                              ...parasites.map(
                                (p) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    p.isEndoparasite
                                        ? Icons.medication_outlined
                                        : Icons.shield_outlined,
                                    color: p.isDueOrOverdue
                                        ? VetColors.danger
                                        : VetColors.secondary,
                                  ),
                                  title: Text(
                                    '${p.isEndoparasite ? 'Vermífugo' : 'Ectoparasiticida'}: ${p.productName}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${p.activeIngredient} • Em ${VetFormatters.date(p.administeredAt)} • Peso: ${VetFormatters.weight(p.weightKg)}',
                                  ),
                                  trailing: p.nextDueAt != null
                                      ? StatusBadge(
                                          label:
                                              'Próx: ${VetFormatters.date(p.nextDueAt)}',
                                          color: p.isDueOrOverdue
                                              ? VetColors.danger
                                              : VetColors.success,
                                        )
                                      : null,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 155,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(value.trim().isEmpty ? '—' : value.trim()),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.event,
    required this.isLast,
    required this.onTap,
  });

  final TimelineEvent event;
  final bool isLast;
  final VoidCallback onTap;

  (IconData, Color) _style() => switch (event.type) {
        TimelineEventType.consultation => (
            Icons.medical_services_outlined,
            VetColors.primary
          ),
        TimelineEventType.vaccination => (
            Icons.vaccines_outlined,
            VetColors.success
          ),
        TimelineEventType.endoparasite => (
            Icons.medication_outlined,
            VetColors.warning
          ),
        TimelineEventType.ectoparasite => (
            Icons.shield_outlined,
            const Color(0xFF7C3AED)
          ),
        TimelineEventType.attachment => (
            Icons.attach_file,
            VetColors.secondary
          ),
        TimelineEventType.appointment => (
            Icons.calendar_month_outlined,
            const Color(0xFF0EA5E9)
          ),
      };

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style();
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.45)),
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Theme.of(context)
                          .dividerColor
                          .withValues(alpha: 0.7),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                event.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                            if (event.badge != null)
                              StatusBadge(label: event.badge!, color: color),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          event.subtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          VetFormatters.dateTime(event.occurredAt),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
