import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vet_core/vet_core.dart';

import '../../state/vet_store.dart';
import '../../widgets/common_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    required this.onNewTutor,
    required this.onNewPatient,
    required this.onNewRecord,
    required this.onOpenPatient,
    required this.onOpenRecord,
    required this.onNavigateTab,
  });

  final VoidCallback onNewTutor;
  final VoidCallback onNewPatient;
  final void Function({String? patientId}) onNewRecord;
  final void Function(String patientId) onOpenPatient;
  final void Function(String recordId) onOpenRecord;
  final void Function(int navIndex) onNavigateTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vetStoreProvider);
    final now = DateTime.now();

    final todayAppointments = state.appointments.where((a) {
      return a.startsAt.year == now.year &&
          a.startsAt.month == now.month &&
          a.startsAt.day == now.day &&
          a.status != AppointmentStatus.cancelled;
    }).toList();

    final upcomingAppointments = state.appointments
        .where((a) =>
            a.startsAt.isAfter(now.subtract(const Duration(hours: 6))) &&
            a.status != AppointmentStatus.cancelled &&
            a.status != AppointmentStatus.completed)
        .toList();

    final draftRecords = state.medicalRecords
        .where((r) => r.status == RecordStatus.draft)
        .toList();

    final scheduledFollowUps = state.medicalRecords
        .where((r) =>
            r.followUpNeeded &&
            r.followUpDate != null &&
            r.followUpDate!.isAfter(now.subtract(const Duration(days: 7))))
        .toList();

    final vaccineAlerts = state.vaccinations
        .where((v) => v.isOverdue || v.isDueSoon)
        .toList()
      ..sort((a, b) =>
          (a.nextDueAt ?? now).compareTo(b.nextDueAt ?? now));

    final parasiteAlerts =
        state.parasites.where((p) => p.isDueOrOverdue).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Painel Clínico',
            subtitle:
                '${state.profile.fullName} • ${state.profile.crmvFormatted} • ${VetFormatters.date(now)}',
            actions: [
              OutlinedButton.icon(
                onPressed: onNewTutor,
                icon: const Icon(Icons.person_add_outlined, size: 18),
                label: const Text('Novo Tutor'),
              ),
              OutlinedButton.icon(
                onPressed: onNewPatient,
                icon: const Icon(Icons.pets_outlined, size: 18),
                label: const Text('Novo Paciente'),
              ),
              FilledButton.icon(
                onPressed: () => onNewRecord(),
                icon: const Icon(Icons.medical_services_outlined, size: 18),
                label: const Text('Iniciar Consulta'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount = width >= 1150
                  ? 6
                  : width >= 820
                      ? 3
                      : 2;
              return GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 166,
                ),
                children: [
                  KpiCard(
                    label: 'Consultas hoje',
                    value: '${todayAppointments.length}',
                    icon: Icons.today_outlined,
                    color: VetColors.primary,
                    caption: 'Agenda',
                    onTap: () => onNavigateTab(5),
                  ),
                  KpiCard(
                    label: 'Prontuários pendentes',
                    value: '${draftRecords.length}',
                    icon: Icons.pending_actions_outlined,
                    color: draftRecords.isEmpty
                        ? VetColors.success
                        : VetColors.warning,
                    caption: draftRecords.isEmpty ? 'Em dia' : 'Rascunho',
                    onTap: () => onNavigateTab(3),
                  ),
                  KpiCard(
                    label: 'Retornos programados',
                    value: '${scheduledFollowUps.length}',
                    icon: Icons.event_repeat_outlined,
                    color: VetColors.secondary,
                    onTap: () => onNavigateTab(3),
                  ),
                  KpiCard(
                    label: 'Pacientes cadastrados',
                    value: '${state.patients.length}',
                    icon: Icons.pets,
                    color: const Color(0xFF7C3AED),
                    caption: '${state.tutors.length} tutores',
                    onTap: () => onNavigateTab(2),
                  ),
                  KpiCard(
                    label: 'Alertas de vacinação',
                    value: '${vaccineAlerts.length}',
                    icon: Icons.vaccines_outlined,
                    color: vaccineAlerts.any((v) => v.isOverdue)
                        ? VetColors.danger
                        : VetColors.warning,
                    caption: vaccineAlerts.any((v) => v.isOverdue)
                        ? 'Atraso'
                        : 'Próx. 30d',
                    onTap: () => onNavigateTab(6),
                  ),
                  KpiCard(
                    label: 'Alertas de parasitas',
                    value: '${parasiteAlerts.length}',
                    icon: Icons.shield_outlined,
                    color: parasiteAlerts.isEmpty
                        ? VetColors.success
                        : VetColors.danger,
                    caption: 'Endo/Ecto',
                    onTap: () => onNavigateTab(6),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 920;
              final leftColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _UpcomingVisitsCard(
                    appointments: upcomingAppointments,
                    state: state,
                    onOpenPatient: onOpenPatient,
                    onStartConsultation: (patientId) =>
                        onNewRecord(patientId: patientId),
                  ),
                  const SizedBox(height: 16),
                  _RecentRecordsCard(
                    records: state.medicalRecords.take(5).toList(),
                    state: state,
                    onOpenRecord: onOpenRecord,
                  ),
                ],
              );
              final rightColumn = _ClinicalAlertsCard(
                vaccineAlerts: vaccineAlerts,
                parasiteAlerts: parasiteAlerts,
                followUps: scheduledFollowUps,
                state: state,
                onOpenPatient: onOpenPatient,
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: leftColumn),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: rightColumn),
                  ],
                );
              }
              return Column(
                children: [
                  leftColumn,
                  const SizedBox(height: 16),
                  rightColumn,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _UpcomingVisitsCard extends StatelessWidget {
  const _UpcomingVisitsCard({
    required this.appointments,
    required this.state,
    required this.onOpenPatient,
    required this.onStartConsultation,
  });

  final List<AppointmentItem> appointments;
  final VetAppState state;
  final void Function(String patientId) onOpenPatient;
  final void Function(String patientId) onStartConsultation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.home_work_outlined, color: VetColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Próximos Atendimentos & Visitas Domiciliares',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (appointments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Nenhum agendamento pendente no momento.'),
              )
            else
              ...appointments.map((apt) {
                final patient = state.patientById(apt.patientId);
                final tutor = state.tutorById(apt.tutorId);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (patient != null)
                            PatientAvatar(patient: patient, radius: 20),
                          const SizedBox(width: 12),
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
                                      patient?.name ?? 'Paciente',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    StatusBadge(
                                      label: apt.type.label,
                                      color: VetColors.secondary,
                                    ),
                                    StatusBadge(
                                      label: apt.status.label,
                                      color: apt.status ==
                                              AppointmentStatus.confirmed
                                          ? VetColors.success
                                          : VetColors.primary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${VetFormatters.dateTime(apt.startsAt)} • Tutor: ${tutor?.fullName ?? '—'}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (apt.visitAddress.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        size: 14,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          apt.visitAddress,
                                          style: theme.textTheme.bodySmall,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Wrap(
                          spacing: 8,
                          children: [
                            TextButton(
                              onPressed: () => onOpenPatient(apt.patientId),
                              child: const Text('Abrir Ficha'),
                            ),
                            FilledButton.tonal(
                              onPressed: () =>
                                  onStartConsultation(apt.patientId),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text('Iniciar Atendimento'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _RecentRecordsCard extends StatelessWidget {
  const _RecentRecordsCard({
    required this.records,
    required this.state,
    required this.onOpenRecord,
  });

  final List<MedicalRecord> records;
  final VetAppState state;
  final void Function(String recordId) onOpenRecord;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.assignment_outlined, color: VetColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Prontuários Recentes',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...records.map((rec) {
              final patient = state.patientById(rec.patientId);
              final tutor = state.tutorById(rec.tutorId);
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                leading: patient != null
                    ? PatientAvatar(patient: patient, radius: 18)
                    : null,
                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${patient?.name ?? 'Paciente'} — ${rec.headline}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: rec.status == RecordStatus.draft
                          ? 'Rascunho'
                          : 'v${rec.version}',
                      color: rec.status == RecordStatus.draft
                          ? VetColors.warning
                          : VetColors.primary,
                    ),
                  ],
                ),
                subtitle: Text(
                  '${VetFormatters.dateTime(rec.attendedAt)} • ${rec.modality.label} • ${tutor?.fullName ?? ''}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => onOpenRecord(rec.id),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ClinicalAlertsCard extends StatelessWidget {
  const _ClinicalAlertsCard({
    required this.vaccineAlerts,
    required this.parasiteAlerts,
    required this.followUps,
    required this.state,
    required this.onOpenPatient,
  });

  final List<VaccinationItem> vaccineAlerts;
  final List<ParasiteControlItem> parasiteAlerts;
  final List<MedicalRecord> followUps;
  final VetAppState state;
  final void Function(String patientId) onOpenPatient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications_active_outlined,
                    color: VetColors.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Alertas Preventivos & Retornos',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (vaccineAlerts.isEmpty &&
                parasiteAlerts.isEmpty &&
                followUps.isEmpty)
              const Text('Sem alertas pendentes no momento.')
            else ...[
              ...vaccineAlerts.map((v) {
                final pet = state.patientById(v.patientId);
                return _AlertRow(
                  color: v.isOverdue ? VetColors.danger : VetColors.warning,
                  icon: Icons.vaccines_outlined,
                  title: '${pet?.name ?? 'Paciente'} • ${v.vaccineName}',
                  subtitle:
                      '${v.isOverdue ? 'Atrasada' : 'Reforço previsto'}: ${VetFormatters.date(v.nextDueAt)}',
                  onTap: () => onOpenPatient(v.patientId),
                );
              }),
              ...parasiteAlerts.map((p) {
                final pet = state.patientById(p.patientId);
                return _AlertRow(
                  color: VetColors.danger,
                  icon: Icons.bug_report_outlined,
                  title:
                      '${pet?.name ?? 'Paciente'} • ${p.isEndoparasite ? 'Vermífugo' : 'Ectoparasita'} (${p.productName})',
                  subtitle: 'Próxima dose: ${VetFormatters.date(p.nextDueAt)}',
                  onTap: () => onOpenPatient(p.patientId),
                );
              }),
              ...followUps.map((r) {
                final pet = state.patientById(r.patientId);
                return _AlertRow(
                  color: VetColors.secondary,
                  icon: Icons.event_repeat,
                  title: '${pet?.name ?? 'Paciente'} • Retorno clínico',
                  subtitle:
                      'Previsto para ${VetFormatters.date(r.followUpDate)} (${r.headline})',
                  onTap: () => onOpenPatient(r.patientId),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: color.withValues(alpha: 0.07),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color.withValues(alpha: 0.24)),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          leading: Icon(icon, color: color, size: 20),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
          ),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
          trailing: const Icon(Icons.chevron_right, size: 18),
          onTap: onTap,
        ),
      ),
    );
  }
}
