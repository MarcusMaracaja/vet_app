import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vet_core/vet_core.dart';

import '../../state/vet_store.dart';
import '../../widgets/common_widgets.dart';

class TutorsScreen extends ConsumerStatefulWidget {
  const TutorsScreen({
    super.key,
    required this.onOpenPatient,
    required this.onAddPatientForTutor,
  });

  final void Function(String patientId) onOpenPatient;
  final void Function(String tutorId) onAddPatientForTutor;

  @override
  ConsumerState<TutorsScreen> createState() => _TutorsScreenState();
}

class _TutorsScreenState extends ConsumerState<TutorsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vetStoreProvider);
    final q = _query.trim().toLowerCase();
    final filtered = state.tutors.where((t) {
      if (q.isEmpty) return true;
      return t.fullName.toLowerCase().contains(q) ||
          t.cpf.toLowerCase().contains(q) ||
          t.whatsapp.toLowerCase().contains(q) ||
          t.city.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Tutores',
                subtitle:
                    '${state.tutors.length} responsáveis cadastrados com vínculo a múltiplos animais',
                actions: [
                  FilledButton.icon(
                    onPressed: () => showTutorFormDialog(context, ref),
                    icon: const Icon(Icons.person_add_outlined, size: 18),
                    label: const Text('Novo Tutor'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar por nome, CPF, WhatsApp ou cidade...',
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateBox(
                  icon: Icons.people_outline,
                  title: 'Nenhum tutor encontrado',
                  subtitle:
                      'Cadastre o responsável pelo paciente para vincular animais, agendamentos e prontuários.',
                  action: FilledButton.icon(
                    onPressed: () => showTutorFormDialog(context, ref),
                    icon: const Icon(Icons.person_add_outlined),
                    label: const Text('Cadastrar Tutor'),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final tutor = filtered[index];
                    final pets = state.patientsForTutor(tutor.id);
                    return _TutorCard(
                      tutor: tutor,
                      pets: pets,
                      onEdit: () =>
                          showTutorFormDialog(context, ref, existing: tutor),
                      onOpenPatient: widget.onOpenPatient,
                      onAddPet: () => widget.onAddPatientForTutor(tutor.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _TutorCard extends StatelessWidget {
  const _TutorCard({
    required this.tutor,
    required this.pets,
    required this.onEdit,
    required this.onOpenPatient,
    required this.onAddPet,
  });

  final Tutor tutor;
  final List<Patient> pets;
  final VoidCallback onEdit;
  final void Function(String patientId) onOpenPatient;
  final VoidCallback onAddPet;

  Future<void> _openWhatsApp() async {
    final digits = VetFormatters.cleanDigits(
      tutor.whatsapp.isNotEmpty ? tutor.whatsapp : tutor.phone,
    );
    if (digits.isEmpty) return;
    final phone = digits.startsWith('55') ? digits : '55$digits';
    final uri = Uri.parse('https://wa.me/$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: VetColors.primary.withValues(alpha: 0.12),
                  foregroundColor: VetColors.primary,
                  child: Text(
                    VetFormatters.initials(tutor.fullName),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tutor.fullName,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          if (tutor.cpf.isNotEmpty)
                            Text(
                              'CPF: ${tutor.cpf}',
                              style: theme.textTheme.bodySmall,
                            ),
                          if (tutor.whatsapp.isNotEmpty)
                            Text(
                              'WhatsApp: ${tutor.whatsapp}',
                              style: theme.textTheme.bodySmall,
                            ),
                          if (tutor.email.isNotEmpty)
                            Text(
                              tutor.email,
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ),
                      if (tutor.fullAddress.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                tutor.fullAddress,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Wrap(
                  spacing: 4,
                  children: [
                    if (tutor.whatsapp.isNotEmpty || tutor.phone.isNotEmpty)
                      IconButton(
                        tooltip: 'Abrir WhatsApp',
                        onPressed: _openWhatsApp,
                        icon: const Icon(
                          Icons.chat_outlined,
                          color: VetColors.success,
                        ),
                      ),
                    IconButton(
                      tooltip: 'Editar tutor',
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
              ],
            ),
            if (tutor.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  tutor.notes,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Animais (${pets.length}):',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                ...pets.map(
                  (pet) => ActionChip(
                    avatar: const Icon(Icons.pets, size: 15),
                    label: Text('${pet.name} (${pet.species.shortLabel})'),
                    onPressed: () => onOpenPatient(pet.id),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16),
                  label: const Text('Adicionar animal'),
                  onPressed: onAddPet,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<Tutor?> showTutorFormDialog(
  BuildContext context,
  WidgetRef ref, {
  Tutor? existing,
}) {
  return showDialog<Tutor>(
    context: context,
    builder: (_) => _TutorFormDialog(existing: existing),
  );
}

class _TutorFormDialog extends ConsumerStatefulWidget {
  const _TutorFormDialog({this.existing});
  final Tutor? existing;

  @override
  ConsumerState<_TutorFormDialog> createState() => _TutorFormDialogState();
}

class _TutorFormDialogState extends ConsumerState<_TutorFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _cpf;
  late final TextEditingController _phone;
  late final TextEditingController _whatsapp;
  late final TextEditingController _email;
  late final TextEditingController _address;
  late final TextEditingController _cep;
  late final TextEditingController _city;
  late final TextEditingController _state;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    _name = TextEditingController(text: t?.fullName ?? '');
    _cpf = TextEditingController(text: t?.cpf ?? '');
    _phone = TextEditingController(text: t?.phone ?? '');
    _whatsapp = TextEditingController(text: t?.whatsapp ?? '');
    _email = TextEditingController(text: t?.email ?? '');
    _address = TextEditingController(text: t?.address ?? '');
    _cep = TextEditingController(text: t?.cep ?? '');
    _city = TextEditingController(text: t?.city ?? '');
    _state = TextEditingController(text: t?.state ?? 'SP');
    _notes = TextEditingController(text: t?.notes ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _cpf.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    _email.dispose();
    _address.dispose();
    _cep.dispose();
    _city.dispose();
    _state.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(vetStoreProvider.notifier);
    final orgId = ref.read(vetStoreProvider).profile.organizationId;
    final tutor = Tutor(
      id: widget.existing?.id ?? notifier.newId('tutor'),
      organizationId: orgId,
      fullName: _name.text.trim(),
      cpf: _cpf.text.trim(),
      phone: _phone.text.trim(),
      whatsapp: _whatsapp.text.trim(),
      email: _email.text.trim(),
      address: _address.text.trim(),
      cep: _cep.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim().toUpperCase(),
      notes: _notes.text.trim(),
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );
    notifier.upsertTutor(tutor);
    Navigator.of(context).pop(tutor);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Cadastrar Tutor' : 'Editar Tutor'),
      content: SizedBox(
        width: 580,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Nome completo *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cpf,
                        decoration: const InputDecoration(
                          labelText: 'CPF',
                          hintText: '000.000.000-00',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _email,
                        decoration: const InputDecoration(labelText: 'E-mail'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _phone,
                        decoration: const InputDecoration(
                          labelText: 'Telefone',
                          hintText: '(11) 3333-4444',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _whatsapp,
                        decoration: const InputDecoration(
                          labelText: 'WhatsApp',
                          hintText: '(11) 99999-9999',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _address,
                  decoration: const InputDecoration(
                    labelText: 'Endereço completo (atendimento domiciliar)',
                    hintText: 'Rua, número, complemento e bairro',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _cep,
                        decoration: const InputDecoration(labelText: 'CEP'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 5,
                      child: TextFormField(
                        controller: _city,
                        decoration: const InputDecoration(labelText: 'Cidade'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _state,
                        decoration: const InputDecoration(labelText: 'UF'),
                        maxLength: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _notes,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Observações (portaria, horários, preferências)',
                  ),
                ),
              ],
            ),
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
          child: const Text('Salvar Tutor'),
        ),
      ],
    );
  }
}
