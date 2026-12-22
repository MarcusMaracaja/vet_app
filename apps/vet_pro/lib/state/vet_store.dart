import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:vet_core/vet_core.dart';

import '../data/seed_data.dart';

class VetAppState {
  const VetAppState({
    required this.initialized,
    required this.themeMode,
    required this.profile,
    required this.tutors,
    required this.patients,
    required this.medicalRecords,
    required this.vaccinations,
    required this.parasites,
    required this.appointments,
    required this.attachments,
    required this.pendingSyncCount,
    this.lastSyncedAt,
  });

  final bool initialized;
  final ThemeMode themeMode;
  final VetProfile profile;
  final List<Tutor> tutors;
  final List<Patient> patients;
  final List<MedicalRecord> medicalRecords;
  final List<VaccinationItem> vaccinations;
  final List<ParasiteControlItem> parasites;
  final List<AppointmentItem> appointments;
  final List<AttachmentItem> attachments;
  final int pendingSyncCount;
  final DateTime? lastSyncedAt;

  factory VetAppState.initial() => VetAppState(
        initialized: false,
        themeMode: ThemeMode.light,
        profile: VetSeedData.defaultProfile(),
        tutors: VetSeedData.initialTutors(),
        patients: VetSeedData.initialPatients(),
        medicalRecords: VetSeedData.initialRecords(),
        vaccinations: VetSeedData.initialVaccinations(),
        parasites: VetSeedData.initialParasites(),
        appointments: VetSeedData.initialAppointments(),
        attachments: VetSeedData.initialAttachments(),
        pendingSyncCount: 0,
        lastSyncedAt: DateTime.now(),
      );

  VetAppState copyWith({
    bool? initialized,
    ThemeMode? themeMode,
    VetProfile? profile,
    List<Tutor>? tutors,
    List<Patient>? patients,
    List<MedicalRecord>? medicalRecords,
    List<VaccinationItem>? vaccinations,
    List<ParasiteControlItem>? parasites,
    List<AppointmentItem>? appointments,
    List<AttachmentItem>? attachments,
    int? pendingSyncCount,
    DateTime? lastSyncedAt,
  }) =>
      VetAppState(
        initialized: initialized ?? this.initialized,
        themeMode: themeMode ?? this.themeMode,
        profile: profile ?? this.profile,
        tutors: tutors ?? this.tutors,
        patients: patients ?? this.patients,
        medicalRecords: medicalRecords ?? this.medicalRecords,
        vaccinations: vaccinations ?? this.vaccinations,
        parasites: parasites ?? this.parasites,
        appointments: appointments ?? this.appointments,
        attachments: attachments ?? this.attachments,
        pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      );

  Tutor? tutorById(String id) {
    for (final t in tutors) {
      if (t.id == id) return t;
    }
    return null;
  }

  Patient? patientById(String id) {
    for (final p in patients) {
      if (p.id == id) return p;
    }
    return null;
  }

  MedicalRecord? recordById(String id) {
    for (final r in medicalRecords) {
      if (r.id == id) return r;
    }
    return null;
  }

  List<Patient> patientsForTutor(String tutorId) =>
      patients.where((p) => p.tutorId == tutorId).toList();

  List<MedicalRecord> recordsForPatient(String patientId) {
    final list = medicalRecords.where((r) => r.patientId == patientId).toList()
      ..sort((a, b) => b.attendedAt.compareTo(a.attendedAt));
    return list;
  }

  List<AttachmentItem> attachmentsForPatient(String patientId) {
    final list = attachments.where((a) => a.patientId == patientId).toList()
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
    return list;
  }

  List<VaccinationItem> vaccinationsForPatient(String patientId) {
    final list = vaccinations.where((v) => v.patientId == patientId).toList()
      ..sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
    return list;
  }

  List<ParasiteControlItem> parasitesForPatient(String patientId) {
    final list = parasites.where((p) => p.patientId == patientId).toList()
      ..sort((a, b) => b.administeredAt.compareTo(a.administeredAt));
    return list;
  }

  List<TimelineEvent> timelineForPatient(String patientId) {
    final events = <TimelineEvent>[];

    for (final r in recordsForPatient(patientId)) {
      events.add(
        TimelineEvent(
          id: 'tl-rec-${r.id}',
          type: TimelineEventType.consultation,
          title: r.headline,
          subtitle:
              '${r.modality.label} • ${r.veterinarianName} • v${r.version}${r.prescriptions.isNotEmpty ? ' • ${r.prescriptions.length} medicamento(s)' : ''}',
          occurredAt: r.attendedAt,
          badge: r.status == RecordStatus.draft ? 'Rascunho' : 'v${r.version}',
          referenceId: r.id,
        ),
      );
    }

    for (final v in vaccinationsForPatient(patientId)) {
      events.add(
        TimelineEvent(
          id: 'tl-vac-${v.id}',
          type: TimelineEventType.vaccination,
          title: 'Vacina: ${v.vaccineName}',
          subtitle:
              '${v.manufacturer} • Lote ${v.batchNumber}${v.nextDueAt != null ? ' • Próx: ${VetFormatters.date(v.nextDueAt)}' : ''}',
          occurredAt: v.appliedAt,
          badge: v.isOverdue
              ? 'Atrasada'
              : (v.isDueSoon ? 'Reforço próximo' : 'Aplicada'),
          referenceId: v.id,
        ),
      );
    }

    for (final p in parasitesForPatient(patientId)) {
      events.add(
        TimelineEvent(
          id: 'tl-par-${p.id}',
          type: p.isEndoparasite
              ? TimelineEventType.endoparasite
              : TimelineEventType.ectoparasite,
          title:
              '${p.isEndoparasite ? 'Vermífugo' : 'Ectoparasiticida'}: ${p.productName}',
          subtitle:
              '${p.activeIngredient}${p.nextDueAt != null ? ' • Próx: ${VetFormatters.date(p.nextDueAt)}' : ''}',
          occurredAt: p.administeredAt,
          badge: p.isDueOrOverdue ? 'Atenção' : 'Em dia',
          referenceId: p.id,
        ),
      );
    }

    for (final a in attachmentsForPatient(patientId)) {
      events.add(
        TimelineEvent(
          id: 'tl-att-${a.id}',
          type: TimelineEventType.attachment,
          title: a.title,
          subtitle:
              '${a.category.label} • ${a.fileName} (${VetFormatters.fileSize(a.sizeBytes)})',
          occurredAt: a.capturedAt,
          badge: a.isImage ? 'Foto' : 'Arquivo',
          referenceId: a.id,
        ),
      );
    }

    for (final apt in appointments.where((x) => x.patientId == patientId)) {
      events.add(
        TimelineEvent(
          id: 'tl-apt-${apt.id}',
          type: TimelineEventType.appointment,
          title: '${apt.type.label} — ${apt.status.label}',
          subtitle:
              '${VetFormatters.dateTime(apt.startsAt)} • ${apt.modality.label}',
          occurredAt: apt.startsAt,
          badge: apt.status.label,
          referenceId: apt.id,
        ),
      );
    }

    events.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return events;
  }

  Map<String, dynamic> toStorageJson() => {
        'themeMode': themeMode.name,
        'profile': profile.toJson(),
        'tutors': tutors.map((e) => e.toJson()).toList(),
        'patients': patients.map((e) => e.toJson()).toList(),
        'medicalRecords': medicalRecords.map((e) => e.toJson()).toList(),
        'vaccinations': vaccinations.map((e) => e.toJson()).toList(),
        'parasites': parasites.map((e) => e.toJson()).toList(),
        'appointments': appointments.map((e) => e.toJson()).toList(),
        'attachments': attachments.map((e) => e.toJson()).toList(),
        'pendingSyncCount': pendingSyncCount,
        'lastSyncedAt': lastSyncedAt?.toIso8601String(),
      };
}

final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

class VetStoreNotifier extends Notifier<VetAppState> {
  static const _storageKey = 'vet_pro_local_store_v2';
  static const _uuid = Uuid();

  @override
  VetAppState build() {
    final preloaded = ref.read(sharedPreferencesProvider);
    if (preloaded != null) {
      final hydrated = _decodeFromPrefs(preloaded);
      if (hydrated != null) return hydrated;
      final seeded = VetAppState.initial().copyWith(initialized: true);
      Future.microtask(() => _persistState(seeded, preloaded));
      return seeded;
    }
    Future.microtask(_loadFromStorage);
    return VetAppState.initial();
  }

  VetAppState? _decodeFromPrefs(SharedPreferences prefs) {
    try {
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return VetAppState(
        initialized: true,
        themeMode: (map['themeMode'] as String?) == 'dark'
            ? ThemeMode.dark
            : ThemeMode.light,
        profile: VetProfile.fromJson(
          Map<String, dynamic>.from(map['profile'] as Map? ?? const {}),
        ),
        tutors: (map['tutors'] as List? ?? const [])
            .map((e) => Tutor.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        patients: (map['patients'] as List? ?? const [])
            .map((e) => Patient.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        medicalRecords: (map['medicalRecords'] as List? ?? const [])
            .map((e) =>
                MedicalRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        vaccinations: (map['vaccinations'] as List? ?? const [])
            .map((e) =>
                VaccinationItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        parasites: (map['parasites'] as List? ?? const [])
            .map((e) => ParasiteControlItem.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList(),
        appointments: (map['appointments'] as List? ?? const [])
            .map((e) =>
                AppointmentItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        attachments: (map['attachments'] as List? ?? const [])
            .map((e) =>
                AttachmentItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        pendingSyncCount: (map['pendingSyncCount'] as num?)?.toInt() ?? 0,
        lastSyncedAt: map['lastSyncedAt'] != null
            ? DateTime.tryParse(map['lastSyncedAt'] as String)
            : null,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hydrated = _decodeFromPrefs(prefs);
      if (hydrated != null) {
        state = hydrated;
      } else {
        state = state.copyWith(initialized: true);
        await _persist();
      }
    } catch (_) {
      state = state.copyWith(initialized: true);
    }
  }

  Future<void> _persistState(
    VetAppState target, [
    SharedPreferences? preloaded,
  ]) async {
    try {
      final prefs = preloaded ?? await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(target.toStorageJson()));
    } catch (_) {
      // Ignora erro de cota caso algum anexo muito grande exceda localStorage no Web
    }
  }

  Future<void> _persist() =>
      _persistState(state, ref.read(sharedPreferencesProvider));

  String newId(String prefix) => '$prefix-${_uuid.v4().substring(0, 8)}';

  void toggleTheme() {
    state = state.copyWith(
      themeMode:
          state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
    _persist();
  }

  void updateProfile(VetProfile profile) {
    state = state.copyWith(
      profile: profile,
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void upsertTutor(Tutor tutor) {
    final idx = state.tutors.indexWhere((t) => t.id == tutor.id);
    final updated = [...state.tutors];
    if (idx >= 0) {
      updated[idx] = tutor;
    } else {
      updated.insert(0, tutor);
    }
    state = state.copyWith(
      tutors: updated,
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void deleteTutor(String id) {
    state = state.copyWith(
      tutors: state.tutors.where((t) => t.id != id).toList(),
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void upsertPatient(Patient patient) {
    final idx = state.patients.indexWhere((p) => p.id == patient.id);
    final updated = [...state.patients];
    if (idx >= 0) {
      updated[idx] = patient;
    } else {
      updated.insert(0, patient);
    }
    state = state.copyWith(
      patients: updated,
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void deletePatient(String id) {
    state = state.copyWith(
      patients: state.patients.where((p) => p.id != id).toList(),
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void saveMedicalRecord(
    MedicalRecord record, {
    String? revisionReason,
  }) {
    final idx = state.medicalRecords.indexWhere((r) => r.id == record.id);
    final updatedList = [...state.medicalRecords];
    MedicalRecord recordToSave = record;

    if (idx >= 0) {
      final existing = updatedList[idx];
      // Edição controlada: preserva snapshot imutável quando prontuário já finalizado é alterado
      if (existing.status == RecordStatus.finalized) {
        final rev = MedicalRecordRevision(
          versionNumber: existing.version,
          editedAt: DateTime.now(),
          editedByName: state.profile.fullName,
          editedByCrmv: state.profile.crmvFormatted,
          reason: (revisionReason ?? '').trim().isEmpty
              ? 'Complemento clínico'
              : revisionReason!.trim(),
          previousSummary:
              'Queixa: ${existing.chiefComplaint.isEmpty ? '—' : existing.chiefComplaint} | Diagnóstico: ${existing.headline} | Conduta: ${existing.treatmentPlan.isEmpty ? '—' : existing.treatmentPlan}',
          snapshot: existing.toClinicalSnapshot(),
        );
        recordToSave = record.copyWith(
          version: existing.version + 1,
          revisions: [rev, ...existing.revisions],
          updatedAt: DateTime.now(),
        );
      } else {
        recordToSave = record.copyWith(updatedAt: DateTime.now());
      }
      updatedList[idx] = recordToSave;
    } else {
      updatedList.insert(0, recordToSave);
    }

    // Atualiza o peso do paciente automaticamente se informado na consulta
    var updatedPatients = state.patients;
    if (recordToSave.weightKg != null) {
      updatedPatients = state.patients.map((p) {
        if (p.id == recordToSave.patientId) {
          return p.copyWith(weightKg: recordToSave.weightKg);
        }
        return p;
      }).toList();
    }

    state = state.copyWith(
      medicalRecords: updatedList,
      patients: updatedPatients,
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void addAttachment(AttachmentItem item) {
    state = state.copyWith(
      attachments: [item, ...state.attachments],
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void toggleAttachmentTutorVisibility(String id) {
    state = state.copyWith(
      attachments: state.attachments
          .map((a) =>
              a.id == id ? a.copyWith(visibleToTutor: !a.visibleToTutor) : a)
          .toList(),
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void deleteAttachment(String id) {
    state = state.copyWith(
      attachments: state.attachments.where((a) => a.id != id).toList(),
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void addVaccination(VaccinationItem item) {
    state = state.copyWith(
      vaccinations: [item, ...state.vaccinations],
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void addParasiteControl(ParasiteControlItem item) {
    state = state.copyWith(
      parasites: [item, ...state.parasites],
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void upsertAppointment(AppointmentItem item) {
    final idx = state.appointments.indexWhere((a) => a.id == item.id);
    final updated = [...state.appointments];
    if (idx >= 0) {
      updated[idx] = item;
    } else {
      updated.add(item);
    }
    updated.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    state = state.copyWith(
      appointments: updated,
      pendingSyncCount: state.pendingSyncCount + 1,
    );
    _persist();
  }

  void markSyncedLocally() {
    state = state.copyWith(
      pendingSyncCount: 0,
      lastSyncedAt: DateTime.now(),
    );
    _persist();
  }

  Future<void> resetDemoData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
    state = VetAppState.initial().copyWith(
      initialized: true,
      themeMode: state.themeMode,
    );
    await _persist();
  }

  String exportJsonBackup() =>
      const JsonEncoder.withIndent('  ').convert(state.toStorageJson());
}

final vetStoreProvider = NotifierProvider<VetStoreNotifier, VetAppState>(
  VetStoreNotifier.new,
);
