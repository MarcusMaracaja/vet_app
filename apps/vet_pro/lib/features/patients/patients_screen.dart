import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vet_core/vet_core.dart';

import '../../state/vet_store.dart';
import '../../widgets/common_widgets.dart';

class PatientsScreen extends ConsumerStatefulWidget {
  const PatientsScreen({
    super.key,
    required this.onOpenPatient,
    required this.onNewRecordForPatient,
  });

  final void Function(String patientId) onOpenPatient;
  final void Function(String patientId) onNewRecordForPatient;

  @override
  ConsumerState<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends ConsumerState<PatientsScreen> {
  String _query = '';
  AnimalSpecies? _speciesFilter;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vetStoreProvider);
    final q = _query.trim().toLowerCase();

    final filtered = state.patients.where((p) {
      if (_speciesFilter != null && p.species != _speciesFilter) return false;
      if (q.isEmpty) return true;
      final tutorName = state.tutorById(p.tutorId)?.fullName.toLowerCase() ?? '';
      return p.name.toLowerCase().contains(q) ||
          p.breed.toLowerCase().contains(q) ||
          p.microchipNumber.toLowerCase().contains(q) ||
          tutorName.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Pacientes',
                subtitle:
                    '${state.patients.length} animais cadastrados com prontuário e linha do tempo',
                actions: [
                  FilledButton.icon(
                    onPressed: () => showPatientFormDialog(context, ref),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Novo Paciente'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar por nome do animal, raça, microchip ou tutor...',
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Todas as espécies'),
                      selected: _speciesFilter == null,
                      onSelected: (_) => setState(() => _speciesFilter = null),
                    ),
                    const SizedBox(width: 8),
                    ...AnimalSpecies.values.map(
                      (sp) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(sp.label),
                          selected: _speciesFilter == sp,
                          onSelected: (_) => setState(() {
                            _speciesFilter = _speciesFilter == sp ? null : sp;
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyStateBox(
                  icon: Icons.pets_outlined,
                  title: 'Nenhum paciente encontrado',
                  subtitle:
                      'Cadastre um animal vinculado ao seu tutor para acompanhar consultas, vacinas e exames.',
                  action: FilledButton.icon(
                    onPressed: () => showPatientFormDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('Cadastrar Paciente'),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 1100
                        ? 3
                        : constraints.maxWidth >= 700
                            ? 2
                            : 1;
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 215,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final pet = filtered[index];
                        final tutor = state.tutorById(pet.tutorId);
                        final recordsCount =
                            state.recordsForPatient(pet.id).length;
                        final attachCount =
                            state.attachmentsForPatient(pet.id).length;

                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => widget.onOpenPatient(pet.id),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      PatientAvatar(patient: pet, radius: 25),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              pet.name,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              '${pet.species.label} • ${pet.breed.isEmpty ? 'SRD' : pet.breed}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              'Tutor: ${tutor?.fullName ?? '—'}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      StatusBadge(
                                        label: pet.ageDisplay,
                                        color: VetColors.secondary,
                                      ),
                                      StatusBadge(
                                        label: VetFormatters.weight(pet.weightKg),
                                        color: VetColors.primary,
                                      ),
                                      if (pet.allergies.isNotEmpty)
                                        const StatusBadge(
                                          label: 'Alergia',
                                          color: VetColors.danger,
                                          icon: Icons.warning_amber_rounded,
                                        ),
                                      if (pet.preexistingConditions.isNotEmpty)
                                        const StatusBadge(
                                          label: 'Condição prévia',
                                          color: VetColors.warning,
                                        ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '$recordsCount consultas • $attachCount anexos',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                      TextButton.icon(
                                        onPressed: () => widget
                                            .onNewRecordForPatient(pet.id),
                                        icon: const Icon(
                                          Icons.medical_services_outlined,
                                          size: 16,
                                        ),
                                        label: const Text('Consultar'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

Future<Patient?> showPatientFormDialog(
  BuildContext context,
  WidgetRef ref, {
  Patient? existing,
  String? preselectedTutorId,
}) {
  return showDialog<Patient>(
    context: context,
    builder: (_) => _PatientFormDialog(
      existing: existing,
      preselectedTutorId: preselectedTutorId,
    ),
  );
}

class _PatientFormDialog extends ConsumerStatefulWidget {
  const _PatientFormDialog({
    this.existing,
    this.preselectedTutorId,
  });

  final Patient? existing;
  final String? preselectedTutorId;

  @override
  ConsumerState<_PatientFormDialog> createState() => _PatientFormDialogState();
}

class _PatientFormDialogState extends ConsumerState<_PatientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  String? _tutorId;
  AnimalSpecies _species = AnimalSpecies.canine;
  AnimalSex _sex = AnimalSex.male;
  ReproductiveStatus _repro = ReproductiveStatus.unknown;
  DateTime? _birthDate;
  String? _photoBase64;

  late final TextEditingController _name;
  late final TextEditingController _breed;
  late final TextEditingController _estimatedAge;
  late final TextEditingController _weight;
  late final TextEditingController _color;
  late final TextEditingController _microchip;
  late final TextEditingController _allergies;
  late final TextEditingController _preexisting;
  late final TextEditingController _clinical;
  late final TextEditingController _diet;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    final tutors = ref.read(vetStoreProvider).tutors;
    _tutorId = p?.tutorId ??
        widget.preselectedTutorId ??
        (tutors.isNotEmpty ? tutors.first.id : null);
    _species = p?.species ?? AnimalSpecies.canine;
    _sex = p?.sex ?? AnimalSex.male;
    _repro = p?.reproductiveStatus ?? ReproductiveStatus.unknown;
    _birthDate = p?.birthDate;
    _photoBase64 = p?.photoBase64;

    _name = TextEditingController(text: p?.name ?? '');
    _breed = TextEditingController(text: p?.breed ?? '');
    _estimatedAge = TextEditingController(text: p?.estimatedAgeLabel ?? '');
    _weight = TextEditingController(
      text: p?.weightKg != null ? p!.weightKg.toString() : '',
    );
    _color = TextEditingController(text: p?.coatColor ?? '');
    _microchip = TextEditingController(text: p?.microchipNumber ?? '');
    _allergies = TextEditingController(text: p?.allergies ?? '');
    _preexisting = TextEditingController(text: p?.preexistingConditions ?? '');
    _clinical = TextEditingController(text: p?.clinicalConditions ?? '');
    _diet = TextEditingController(text: p?.dietInfo ?? '');
    _notes = TextEditingController(text: p?.generalNotes ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    _estimatedAge.dispose();
    _weight.dispose();
    _color.dispose();
    _microchip.dispose();
    _allergies.dispose();
    _preexisting.dispose();
    _clinical.dispose();
    _diet.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        _photoBase64 = base64Encode(bytes);
      });
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate() || _tutorId == null) return;
    final notifier = ref.read(vetStoreProvider.notifier);
    final orgId = ref.read(vetStoreProvider).profile.organizationId;
    final parsedWeight =
        double.tryParse(_weight.text.trim().replaceAll(',', '.'));

    final patient = Patient(
      id: widget.existing?.id ?? notifier.newId('pet'),
      organizationId: orgId,
      tutorId: _tutorId!,
      name: _name.text.trim(),
      species: _species,
      breed: _breed.text.trim(),
      sex: _sex,
      birthDate: _birthDate,
      estimatedAgeLabel: _estimatedAge.text.trim(),
      weightKg: parsedWeight,
      coatColor: _color.text.trim(),
      microchipNumber: _microchip.text.trim(),
      reproductiveStatus: _repro,
      allergies: _allergies.text.trim(),
      preexistingConditions: _preexisting.text.trim(),
      clinicalConditions: _clinical.text.trim(),
      dietInfo: _diet.text.trim(),
      generalNotes: _notes.text.trim(),
      photoBase64: _photoBase64,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );
    notifier.upsertPatient(patient);
    Navigator.of(context).pop(patient);
  }

  @override
  Widget build(BuildContext context) {
    final tutors = ref.watch(vetStoreProvider).tutors;
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Cadastrar Paciente' : 'Editar Paciente',
      ),
      content: SizedBox(
        width: 640,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor:
                            VetColors.primary.withValues(alpha: 0.12),
                        backgroundImage: _photoBase64 != null
                            ? MemoryImage(base64Decode(_photoBase64!))
                            : null,
                        child: _photoBase64 == null
                            ? const Icon(Icons.add_a_photo_outlined,
                                color: VetColors.primary)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _tutorId,
                        decoration:
                            const InputDecoration(labelText: 'Tutor responsável *'),
                        items: tutors
                            .map((t) => DropdownMenuItem(
                                  value: t.id,
                                  child: Text(t.fullName),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _tutorId = v),
                        validator: (v) =>
                            v == null ? 'Selecione o tutor' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _name,
                        decoration:
                            const InputDecoration(labelText: 'Nome do animal *'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe o nome'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<AnimalSpecies>(
                        isExpanded: true,
                        initialValue: _species,
                        decoration: const InputDecoration(labelText: 'Espécie'),
                        items: AnimalSpecies.values
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _species = v ?? AnimalSpecies.canine),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _breed,
                        decoration: const InputDecoration(labelText: 'Raça'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<AnimalSex>(
                        isExpanded: true,
                        initialValue: _sex,
                        decoration: const InputDecoration(labelText: 'Sexo'),
                        items: AnimalSex.values
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _sex = v ?? AnimalSex.unknown),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _birthDate ??
                                DateTime.now()
                                    .subtract(const Duration(days: 365 * 2)),
                            firstDate: DateTime(1995),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(() => _birthDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Data de nascimento',
                            suffixIcon: Icon(Icons.calendar_today, size: 18),
                          ),
                          child: Text(
                            _birthDate != null
                                ? VetFormatters.date(_birthDate)
                                : 'Selecionar data',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _estimatedAge,
                        decoration: const InputDecoration(
                          labelText: 'Ou idade estimada',
                          hintText: 'Ex: ~3 anos',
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
                        controller: _weight,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Peso (kg)',
                          hintText: 'Ex: 12.5',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<ReproductiveStatus>(
                        isExpanded: true,
                        initialValue: _repro,
                        decoration: const InputDecoration(
                          labelText: 'Estado reprodutivo',
                        ),
                        items: ReproductiveStatus.values
                            .map((r) => DropdownMenuItem(
                                  value: r,
                                  child: Text(r.label),
                                ))
                            .toList(),
                        onChanged: (v) => setState(
                            () => _repro = v ?? ReproductiveStatus.unknown),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _color,
                        decoration: const InputDecoration(
                          labelText: 'Cor e características físicas',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _microchip,
                        decoration: const InputDecoration(
                          labelText: 'Número de microchip',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _allergies,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Histórico de alergias (alerta clínico)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _preexisting,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Doenças preexistentes',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _clinical,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Condições clínicas relevantes / comportamento',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _diet,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Alimentação',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notes,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Observações gerais',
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
          child: const Text('Salvar Paciente'),
        ),
      ],
    );
  }
}
