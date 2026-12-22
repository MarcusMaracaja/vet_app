import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vet_core/vet_core.dart';

import '../../state/vet_store.dart';
import '../../widgets/common_widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _clinic;
  late final TextEditingController _name;
  late final TextEditingController _crmv;
  late final TextEditingController _uf;
  late final TextEditingController _specialty;
  late final TextEditingController _phone;
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    final p = ref.read(vetStoreProvider).profile;
    _clinic = TextEditingController(text: p.clinicName);
    _name = TextEditingController(text: p.fullName);
    _crmv = TextEditingController(text: p.crmvNumber);
    _uf = TextEditingController(text: p.crmvUf);
    _specialty = TextEditingController(text: p.specialty);
    _phone = TextEditingController(text: p.phone);
    _email = TextEditingController(text: p.email);
  }

  @override
  void dispose() {
    for (final c in [_clinic, _name, _crmv, _uf, _specialty, _phone, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  void _saveProfile() {
    final current = ref.read(vetStoreProvider).profile;
    ref.read(vetStoreProvider.notifier).updateProfile(
          current.copyWith(
            clinicName: _clinic.text.trim(),
            fullName: _name.text.trim(),
            crmvNumber: _crmv.text.trim(),
            crmvUf: _uf.text.trim().toUpperCase(),
            specialty: _specialty.text.trim(),
            phone: _phone.text.trim(),
            email: _email.text.trim(),
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perfil profissional e CRMV atualizados com sucesso.'),
      ),
    );
  }

  void _syncControllers(VetProfile p) {
    if (_clinic.text != p.clinicName) _clinic.text = p.clinicName;
    if (_name.text != p.fullName) _name.text = p.fullName;
    if (_crmv.text != p.crmvNumber) _crmv.text = p.crmvNumber;
    if (_uf.text != p.crmvUf) _uf.text = p.crmvUf;
    if (_specialty.text != p.specialty) _specialty.text = p.specialty;
    if (_phone.text != p.phone) _phone.text = p.phone;
    if (_email.text != p.email) _email.text = p.email;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<VetProfile>(
      vetStoreProvider.select((s) => s.profile),
      (_, next) => _syncControllers(next),
    );
    final state = ref.watch(vetStoreProvider);
    final isDark = state.themeMode == ThemeMode.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Configurações & Perfil Profissional',
            subtitle:
                'Identidade do médico-veterinário (CRMV), tema visual, sincronização offline e exportação LGPD',
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Identificação do Médico-Veterinário (usada em prontuários e PDFs)',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _clinic,
                          decoration: const InputDecoration(
                            labelText: 'Nome da marca / serviço domiciliar',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _name,
                          decoration: const InputDecoration(
                            labelText: 'Nome completo do veterinário',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _crmv,
                          decoration: const InputDecoration(labelText: 'CRMV'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 1,
                        child: TextField(
                          controller: _uf,
                          maxLength: 2,
                          decoration: const InputDecoration(labelText: 'UF'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 4,
                        child: TextField(
                          controller: _specialty,
                          decoration: const InputDecoration(
                            labelText: 'Especialidade / atuação',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _phone,
                          decoration: const InputDecoration(
                            labelText: 'Telefone / WhatsApp',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _email,
                          decoration: const InputDecoration(labelText: 'E-mail'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _saveProfile,
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Salvar Perfil Profissional'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                    color: VetColors.primary,
                  ),
                  title: const Text('Tema Escuro'),
                  subtitle: const Text(
                    'Alterna a interface entre modo claro e escuro (Seção 7).',
                  ),
                  value: isDark,
                  onChanged: (_) =>
                      ref.read(vetStoreProvider.notifier).toggleTheme(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    state.pendingSyncCount == 0
                        ? Icons.cloud_done_outlined
                        : Icons.sync_outlined,
                    color: state.pendingSyncCount == 0
                        ? VetColors.success
                        : VetColors.warning,
                  ),
                  title: Text(
                    state.pendingSyncCount == 0
                        ? 'Armazenamento Local Offline Sincronizado'
                        : '${state.pendingSyncCount} alteração(ões) na fila local offline',
                  ),
                  subtitle: Text(
                    'Última confirmação: ${VetFormatters.dateTime(state.lastSyncedAt)} • Pronto para conectar ao Supabase (sa-east-1).',
                  ),
                  trailing: OutlinedButton(
                    onPressed: () {
                      ref.read(vetStoreProvider.notifier).markSyncedLocally();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fila local verificada e marcada como sincronizada.'),
                        ),
                      );
                    },
                    child: const Text('Sincronizar'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.download_outlined,
                    color: VetColors.secondary,
                  ),
                  title: const Text('Exportar Backup JSON (Portabilidade LGPD)'),
                  subtitle: const Text(
                    'Copia todo o banco local (tutores, pacientes, prontuários e revisões) em JSON.',
                  ),
                  trailing: OutlinedButton(
                    onPressed: () async {
                      final json = ref
                          .read(vetStoreProvider.notifier)
                          .exportJsonBackup();
                      await Clipboard.setData(ClipboardData(text: json));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Backup JSON copiado (${VetFormatters.fileSize(json.length)}).',
                          ),
                        ),
                      );
                    },
                    child: const Text('Copiar JSON'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.restart_alt,
                    color: VetColors.danger,
                  ),
                  title: const Text('Restaurar dados de demonstração'),
                  subtitle: const Text(
                    'Reinicia o banco local com os tutores, pacientes e exemplos iniciais.',
                  ),
                  trailing: OutlinedButton(
                    onPressed: () async {
                      await ref.read(vetStoreProvider.notifier).resetDemoData();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Dados de demonstração restaurados.'),
                        ),
                      );
                    },
                    child: const Text('Restaurar'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Stage2OverviewScreen extends ConsumerWidget {
  const Stage2OverviewScreen({
    super.key,
    required this.mode,
    required this.onOpenPatient,
  });

  final String mode; // 'agenda' | 'preventives' | 'documents'
  final void Function(String patientId) onOpenPatient;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(vetStoreProvider);

    if (mode == 'agenda') {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'Agenda de Atendimentos',
              subtitle:
                  'Resumo integrado da Etapa 1 • Calendário completo (dia/semana/mês) será expandido na Etapa 2',
            ),
            const SizedBox(height: 16),
            ...state.appointments.map((apt) {
              final pet = state.patientById(apt.patientId);
              final tutor = state.tutorById(apt.tutorId);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: pet != null
                      ? PatientAvatar(patient: pet, radius: 20)
                      : null,
                  title: Text(
                    '${pet?.name ?? 'Paciente'} • ${apt.type.label}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${VetFormatters.dateTime(apt.startsAt)} • ${tutor?.fullName ?? ''}\n${apt.visitAddress}',
                  ),
                  isThreeLine: true,
                  trailing: StatusBadge(
                    label: apt.status.label,
                    color: apt.status == AppointmentStatus.confirmed
                        ? VetColors.success
                        : VetColors.primary,
                  ),
                  onTap: () => onOpenPatient(apt.patientId),
                ),
              );
            }),
          ],
        ),
      );
    }

    if (mode == 'preventives') {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: 'Vacinação & Controle Parasitário',
              subtitle:
                  'Visão consolidada de alertas (Carteira PDF e gestão completa entram na Etapa 2)',
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vacinas (${state.vaccinations.length})',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    ...state.vaccinations.map((v) {
                      final pet = state.patientById(v.patientId);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.vaccines_outlined,
                            color: VetColors.primary),
                        title: Text('${pet?.name ?? ''} — ${v.vaccineName}'),
                        subtitle: Text(
                          'Aplicada: ${VetFormatters.date(v.appliedAt)} • Lote ${v.batchNumber}',
                        ),
                        trailing: StatusBadge(
                          label: v.nextDueAt == null
                              ? 'OK'
                              : 'Próx: ${VetFormatters.date(v.nextDueAt)}',
                          color: v.isOverdue
                              ? VetColors.danger
                              : (v.isDueSoon
                                  ? VetColors.warning
                                  : VetColors.success),
                        ),
                        onTap: () => onOpenPatient(v.patientId),
                      );
                    }),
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
                      'Endo e Ectoparasitas (${state.parasites.length})',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    ...state.parasites.map((p) {
                      final pet = state.patientById(p.patientId);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          p.isEndoparasite
                              ? Icons.medication_outlined
                              : Icons.shield_outlined,
                          color: VetColors.secondary,
                        ),
                        title: Text(
                          '${pet?.name ?? ''} — ${p.productName} (${p.isEndoparasite ? 'Endoparasita' : 'Ectoparasita'})',
                        ),
                        subtitle: Text(
                          '${p.activeIngredient} • Em ${VetFormatters.date(p.administeredAt)}',
                        ),
                        trailing: StatusBadge(
                          label: 'Próx: ${VetFormatters.date(p.nextDueAt)}',
                          color: p.isDueOrOverdue
                              ? VetColors.danger
                              : VetColors.success,
                        ),
                        onTap: () => onOpenPatient(p.patientId),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    const docs = [
      '1. Atestado de saúde animal',
      '2. Atestado de vacinação',
      '3. Receita veterinária',
      '4. Solicitação de exames',
      '5. Autorização para procedimentos',
      '6. Termo de consentimento informado',
      '7. Termo de autorização para procedimentos cirúrgicos',
      '8. Termo de responsabilidade',
      '9. Relatório clínico',
      '10. Encaminhamento veterinário',
      '11. Declaração de comparecimento',
      '12. Carteira de vacinação digital (PDF)',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(
            title: 'Emissão de Documentos Veterinários (Etapa 2)',
            subtitle:
                'Os 12 modelos editáveis da Seção 5 com auto-preenchimento, CRMV e exportação PDF (prontuário já gera PDF na Etapa 1)',
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: docs
                    .map(
                      (d) => Chip(
                        avatar: const Icon(Icons.description_outlined,
                            size: 16, color: VetColors.primary),
                        label: Text(d),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
