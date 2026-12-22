import 'enums.dart';

class VetProfile {
  const VetProfile({
    required this.id,
    required this.organizationId,
    required this.clinicName,
    required this.fullName,
    required this.crmvNumber,
    required this.crmvUf,
    required this.specialty,
    required this.phone,
    required this.email,
  });

  final String id;
  final String organizationId;
  final String clinicName;
  final String fullName;
  final String crmvNumber;
  final String crmvUf;
  final String specialty;
  final String phone;
  final String email;

  String get crmvFormatted => 'CRMV-$crmvUf $crmvNumber';

  VetProfile copyWith({
    String? clinicName,
    String? fullName,
    String? crmvNumber,
    String? crmvUf,
    String? specialty,
    String? phone,
    String? email,
  }) =>
      VetProfile(
        id: id,
        organizationId: organizationId,
        clinicName: clinicName ?? this.clinicName,
        fullName: fullName ?? this.fullName,
        crmvNumber: crmvNumber ?? this.crmvNumber,
        crmvUf: crmvUf ?? this.crmvUf,
        specialty: specialty ?? this.specialty,
        phone: phone ?? this.phone,
        email: email ?? this.email,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'organizationId': organizationId,
        'clinicName': clinicName,
        'fullName': fullName,
        'crmvNumber': crmvNumber,
        'crmvUf': crmvUf,
        'specialty': specialty,
        'phone': phone,
        'email': email,
      };

  factory VetProfile.fromJson(Map<String, dynamic> json) => VetProfile(
        id: json['id'] as String? ?? 'vet-1',
        organizationId: json['organizationId'] as String? ?? 'org-1',
        clinicName: json['clinicName'] as String? ?? 'Atendimento Veterinário Domiciliar',
        fullName: json['fullName'] as String? ?? 'Dr(a). Veterinário(a)',
        crmvNumber: json['crmvNumber'] as String? ?? '00000',
        crmvUf: json['crmvUf'] as String? ?? 'SP',
        specialty: json['specialty'] as String? ?? 'Clínica Médica de Pequenos Animais',
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
      );
}

class Tutor {
  const Tutor({
    required this.id,
    required this.organizationId,
    required this.fullName,
    required this.cpf,
    required this.phone,
    required this.whatsapp,
    required this.email,
    required this.address,
    required this.cep,
    required this.city,
    required this.state,
    required this.notes,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String fullName;
  final String cpf;
  final String phone;
  final String whatsapp;
  final String email;
  final String address;
  final String cep;
  final String city;
  final String state;
  final String notes;
  final DateTime createdAt;

  String get fullAddress {
    final parts = [
      if (address.trim().isNotEmpty) address.trim(),
      if (city.trim().isNotEmpty || state.trim().isNotEmpty)
        '${city.trim()}${state.trim().isNotEmpty ? ' - ${state.trim()}' : ''}',
      if (cep.trim().isNotEmpty) 'CEP: ${cep.trim()}',
    ];
    return parts.join(' • ');
  }

  Tutor copyWith({
    String? fullName,
    String? cpf,
    String? phone,
    String? whatsapp,
    String? email,
    String? address,
    String? cep,
    String? city,
    String? state,
    String? notes,
  }) =>
      Tutor(
        id: id,
        organizationId: organizationId,
        fullName: fullName ?? this.fullName,
        cpf: cpf ?? this.cpf,
        phone: phone ?? this.phone,
        whatsapp: whatsapp ?? this.whatsapp,
        email: email ?? this.email,
        address: address ?? this.address,
        cep: cep ?? this.cep,
        city: city ?? this.city,
        state: state ?? this.state,
        notes: notes ?? this.notes,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'organizationId': organizationId,
        'fullName': fullName,
        'cpf': cpf,
        'phone': phone,
        'whatsapp': whatsapp,
        'email': email,
        'address': address,
        'cep': cep,
        'city': city,
        'state': state,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Tutor.fromJson(Map<String, dynamic> json) => Tutor(
        id: json['id'] as String,
        organizationId: json['organizationId'] as String? ?? 'org-1',
        fullName: json['fullName'] as String? ?? '',
        cpf: json['cpf'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        whatsapp: json['whatsapp'] as String? ?? '',
        email: json['email'] as String? ?? '',
        address: json['address'] as String? ?? '',
        cep: json['cep'] as String? ?? '',
        city: json['city'] as String? ?? '',
        state: json['state'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class Patient {
  const Patient({
    required this.id,
    required this.organizationId,
    required this.tutorId,
    required this.name,
    required this.species,
    required this.breed,
    required this.sex,
    this.birthDate,
    this.estimatedAgeLabel = '',
    this.weightKg,
    this.coatColor = '',
    this.microchipNumber = '',
    this.reproductiveStatus = ReproductiveStatus.unknown,
    this.allergies = '',
    this.preexistingConditions = '',
    this.clinicalConditions = '',
    this.dietInfo = '',
    this.generalNotes = '',
    this.photoBase64,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String tutorId;
  final String name;
  final AnimalSpecies species;
  final String breed;
  final AnimalSex sex;
  final DateTime? birthDate;
  final String estimatedAgeLabel;
  final double? weightKg;
  final String coatColor;
  final String microchipNumber;
  final ReproductiveStatus reproductiveStatus;
  final String allergies;
  final String preexistingConditions;
  final String clinicalConditions;
  final String dietInfo;
  final String generalNotes;
  final String? photoBase64;
  final DateTime createdAt;

  bool get hasClinicalAlerts =>
      allergies.trim().isNotEmpty || preexistingConditions.trim().isNotEmpty;

  String get ageDisplay {
    if (birthDate != null) {
      final now = DateTime.now();
      var years = now.year - birthDate!.year;
      var months = now.month - birthDate!.month;
      if (now.day < birthDate!.day) months--;
      if (months < 0) {
        years--;
        months += 12;
      }
      if (years <= 0) {
        return months <= 1 ? '1 mês' : '$months meses';
      }
      if (months == 0) {
        return years == 1 ? '1 ano' : '$years anos';
      }
      return '${years}a ${months}m';
    }
    return estimatedAgeLabel.trim().isNotEmpty
        ? estimatedAgeLabel.trim()
        : 'Idade não informada';
  }

  Patient copyWith({
    String? tutorId,
    String? name,
    AnimalSpecies? species,
    String? breed,
    AnimalSex? sex,
    DateTime? birthDate,
    bool clearBirthDate = false,
    String? estimatedAgeLabel,
    double? weightKg,
    bool clearWeight = false,
    String? coatColor,
    String? microchipNumber,
    ReproductiveStatus? reproductiveStatus,
    String? allergies,
    String? preexistingConditions,
    String? clinicalConditions,
    String? dietInfo,
    String? generalNotes,
    String? photoBase64,
    bool clearPhoto = false,
  }) =>
      Patient(
        id: id,
        organizationId: organizationId,
        tutorId: tutorId ?? this.tutorId,
        name: name ?? this.name,
        species: species ?? this.species,
        breed: breed ?? this.breed,
        sex: sex ?? this.sex,
        birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
        estimatedAgeLabel: estimatedAgeLabel ?? this.estimatedAgeLabel,
        weightKg: clearWeight ? null : (weightKg ?? this.weightKg),
        coatColor: coatColor ?? this.coatColor,
        microchipNumber: microchipNumber ?? this.microchipNumber,
        reproductiveStatus: reproductiveStatus ?? this.reproductiveStatus,
        allergies: allergies ?? this.allergies,
        preexistingConditions:
            preexistingConditions ?? this.preexistingConditions,
        clinicalConditions: clinicalConditions ?? this.clinicalConditions,
        dietInfo: dietInfo ?? this.dietInfo,
        generalNotes: generalNotes ?? this.generalNotes,
        photoBase64: clearPhoto ? null : (photoBase64 ?? this.photoBase64),
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'organizationId': organizationId,
        'tutorId': tutorId,
        'name': name,
        'species': species.name,
        'breed': breed,
        'sex': sex.name,
        'birthDate': birthDate?.toIso8601String(),
        'estimatedAgeLabel': estimatedAgeLabel,
        'weightKg': weightKg,
        'coatColor': coatColor,
        'microchipNumber': microchipNumber,
        'reproductiveStatus': reproductiveStatus.name,
        'allergies': allergies,
        'preexistingConditions': preexistingConditions,
        'clinicalConditions': clinicalConditions,
        'dietInfo': dietInfo,
        'generalNotes': generalNotes,
        'photoBase64': photoBase64,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
        id: json['id'] as String,
        organizationId: json['organizationId'] as String? ?? 'org-1',
        tutorId: json['tutorId'] as String,
        name: json['name'] as String? ?? '',
        species: AnimalSpecies.fromName(json['species'] as String?),
        breed: json['breed'] as String? ?? '',
        sex: AnimalSex.fromName(json['sex'] as String?),
        birthDate: json['birthDate'] != null
            ? DateTime.tryParse(json['birthDate'] as String)
            : null,
        estimatedAgeLabel: json['estimatedAgeLabel'] as String? ?? '',
        weightKg: (json['weightKg'] as num?)?.toDouble(),
        coatColor: json['coatColor'] as String? ?? '',
        microchipNumber: json['microchipNumber'] as String? ?? '',
        reproductiveStatus:
            ReproductiveStatus.fromName(json['reproductiveStatus'] as String?),
        allergies: json['allergies'] as String? ?? '',
        preexistingConditions: json['preexistingConditions'] as String? ?? '',
        clinicalConditions: json['clinicalConditions'] as String? ?? '',
        dietInfo: json['dietInfo'] as String? ?? '',
        generalNotes: json['generalNotes'] as String? ?? '',
        photoBase64: json['photoBase64'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class PrescriptionItem {
  const PrescriptionItem({
    required this.medication,
    required this.dosage,
    required this.route,
    required this.frequency,
    required this.duration,
    this.notes = '',
  });

  final String medication;
  final String dosage;
  final String route;
  final String frequency;
  final String duration;
  final String notes;

  Map<String, dynamic> toJson() => {
        'medication': medication,
        'dosage': dosage,
        'route': route,
        'frequency': frequency,
        'duration': duration,
        'notes': notes,
      };

  factory PrescriptionItem.fromJson(Map<String, dynamic> json) =>
      PrescriptionItem(
        medication: json['medication'] as String? ?? '',
        dosage: json['dosage'] as String? ?? '',
        route: json['route'] as String? ?? 'Oral (VO)',
        frequency: json['frequency'] as String? ?? '',
        duration: json['duration'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      );
}

class MedicalRecordRevision {
  const MedicalRecordRevision({
    required this.versionNumber,
    required this.editedAt,
    required this.editedByName,
    required this.editedByCrmv,
    required this.reason,
    required this.previousSummary,
    required this.snapshot,
  });

  final int versionNumber;
  final DateTime editedAt;
  final String editedByName;
  final String editedByCrmv;
  final String reason;
  final String previousSummary;
  final Map<String, dynamic> snapshot;

  Map<String, dynamic> toJson() => {
        'versionNumber': versionNumber,
        'editedAt': editedAt.toIso8601String(),
        'editedByName': editedByName,
        'editedByCrmv': editedByCrmv,
        'reason': reason,
        'previousSummary': previousSummary,
        'snapshot': snapshot,
      };

  factory MedicalRecordRevision.fromJson(Map<String, dynamic> json) =>
      MedicalRecordRevision(
        versionNumber: json['versionNumber'] as int? ?? 1,
        editedAt: DateTime.tryParse(json['editedAt'] as String? ?? '') ??
            DateTime.now(),
        editedByName: json['editedByName'] as String? ?? '',
        editedByCrmv: json['editedByCrmv'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        previousSummary: json['previousSummary'] as String? ?? '',
        snapshot: Map<String, dynamic>.from(
          json['snapshot'] as Map? ?? const {},
        ),
      );
}

class MedicalRecord {
  const MedicalRecord({
    required this.id,
    required this.organizationId,
    required this.patientId,
    required this.tutorId,
    required this.attendedAt,
    required this.veterinarianName,
    required this.veterinarianCrmv,
    this.modality = AttendanceModality.homeVisit,
    this.status = RecordStatus.finalized,
    // Anamnese
    this.chiefComplaint = '',
    this.historyPresentIllness = '',
    this.pastMedicalHistory = '',
    this.dietNotes = '',
    this.vaccinationNotes = '',
    this.dewormingNotes = '',
    this.ectoparasiteNotes = '',
    this.additionalAnamnesis = '',
    // Exame Físico
    this.weightKg,
    this.heartRateBpm,
    this.respiratoryRateMpm,
    this.temperatureC,
    this.capillaryRefillSec,
    this.mucousMembranes = '',
    this.hydrationStatus = '',
    this.lymphNodes = '',
    this.abdominalExam = '',
    this.dermatologicalExam = '',
    this.musculoskeletalExam = '',
    this.otherPhysicalExam = '',
    // Avaliação Clínica
    this.suspectedDiagnoses = '',
    this.confirmedDiagnoses = '',
    this.differentialDiagnoses = '',
    this.examInterpretation = '',
    // Conduta
    this.treatmentPlan = '',
    this.prescriptions = const [],
    this.recommendations = '',
    this.examRequests = '',
    this.followUpNeeded = false,
    this.followUpDate,
    // Controle & Auditoria
    this.version = 1,
    this.visibleToTutor = true,
    this.revisions = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String organizationId;
  final String patientId;
  final String tutorId;
  final DateTime attendedAt;
  final String veterinarianName;
  final String veterinarianCrmv;
  final AttendanceModality modality;
  final RecordStatus status;

  final String chiefComplaint;
  final String historyPresentIllness;
  final String pastMedicalHistory;
  final String dietNotes;
  final String vaccinationNotes;
  final String dewormingNotes;
  final String ectoparasiteNotes;
  final String additionalAnamnesis;

  final double? weightKg;
  final int? heartRateBpm;
  final int? respiratoryRateMpm;
  final double? temperatureC;
  final double? capillaryRefillSec;
  final String mucousMembranes;
  final String hydrationStatus;
  final String lymphNodes;
  final String abdominalExam;
  final String dermatologicalExam;
  final String musculoskeletalExam;
  final String otherPhysicalExam;

  final String suspectedDiagnoses;
  final String confirmedDiagnoses;
  final String differentialDiagnoses;
  final String examInterpretation;

  final String treatmentPlan;
  final List<PrescriptionItem> prescriptions;
  final String recommendations;
  final String examRequests;
  final bool followUpNeeded;
  final DateTime? followUpDate;

  final int version;
  final bool visibleToTutor;
  final List<MedicalRecordRevision> revisions;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get headline {
    if (confirmedDiagnoses.trim().isNotEmpty) return confirmedDiagnoses.trim();
    if (suspectedDiagnoses.trim().isNotEmpty) return suspectedDiagnoses.trim();
    if (chiefComplaint.trim().isNotEmpty) return chiefComplaint.trim();
    return 'Consulta Veterinária';
  }

  Map<String, dynamic> toClinicalSnapshot() => {
        'chiefComplaint': chiefComplaint,
        'historyPresentIllness': historyPresentIllness,
        'confirmedDiagnoses': confirmedDiagnoses,
        'suspectedDiagnoses': suspectedDiagnoses,
        'treatmentPlan': treatmentPlan,
        'recommendations': recommendations,
        'temperatureC': temperatureC,
        'heartRateBpm': heartRateBpm,
        'respiratoryRateMpm': respiratoryRateMpm,
        'weightKg': weightKg,
        'prescriptions': prescriptions.map((e) => e.toJson()).toList(),
      };

  MedicalRecord copyWith({
    DateTime? attendedAt,
    String? veterinarianName,
    String? veterinarianCrmv,
    AttendanceModality? modality,
    RecordStatus? status,
    String? chiefComplaint,
    String? historyPresentIllness,
    String? pastMedicalHistory,
    String? dietNotes,
    String? vaccinationNotes,
    String? dewormingNotes,
    String? ectoparasiteNotes,
    String? additionalAnamnesis,
    double? weightKg,
    bool clearWeight = false,
    int? heartRateBpm,
    bool clearHr = false,
    int? respiratoryRateMpm,
    bool clearRr = false,
    double? temperatureC,
    bool clearTemp = false,
    double? capillaryRefillSec,
    bool clearTpc = false,
    String? mucousMembranes,
    String? hydrationStatus,
    String? lymphNodes,
    String? abdominalExam,
    String? dermatologicalExam,
    String? musculoskeletalExam,
    String? otherPhysicalExam,
    String? suspectedDiagnoses,
    String? confirmedDiagnoses,
    String? differentialDiagnoses,
    String? examInterpretation,
    String? treatmentPlan,
    List<PrescriptionItem>? prescriptions,
    String? recommendations,
    String? examRequests,
    bool? followUpNeeded,
    DateTime? followUpDate,
    bool clearFollowUpDate = false,
    int? version,
    bool? visibleToTutor,
    List<MedicalRecordRevision>? revisions,
    DateTime? updatedAt,
  }) =>
      MedicalRecord(
        id: id,
        organizationId: organizationId,
        patientId: patientId,
        tutorId: tutorId,
        attendedAt: attendedAt ?? this.attendedAt,
        veterinarianName: veterinarianName ?? this.veterinarianName,
        veterinarianCrmv: veterinarianCrmv ?? this.veterinarianCrmv,
        modality: modality ?? this.modality,
        status: status ?? this.status,
        chiefComplaint: chiefComplaint ?? this.chiefComplaint,
        historyPresentIllness:
            historyPresentIllness ?? this.historyPresentIllness,
        pastMedicalHistory: pastMedicalHistory ?? this.pastMedicalHistory,
        dietNotes: dietNotes ?? this.dietNotes,
        vaccinationNotes: vaccinationNotes ?? this.vaccinationNotes,
        dewormingNotes: dewormingNotes ?? this.dewormingNotes,
        ectoparasiteNotes: ectoparasiteNotes ?? this.ectoparasiteNotes,
        additionalAnamnesis: additionalAnamnesis ?? this.additionalAnamnesis,
        weightKg: clearWeight ? null : (weightKg ?? this.weightKg),
        heartRateBpm: clearHr ? null : (heartRateBpm ?? this.heartRateBpm),
        respiratoryRateMpm:
            clearRr ? null : (respiratoryRateMpm ?? this.respiratoryRateMpm),
        temperatureC: clearTemp ? null : (temperatureC ?? this.temperatureC),
        capillaryRefillSec:
            clearTpc ? null : (capillaryRefillSec ?? this.capillaryRefillSec),
        mucousMembranes: mucousMembranes ?? this.mucousMembranes,
        hydrationStatus: hydrationStatus ?? this.hydrationStatus,
        lymphNodes: lymphNodes ?? this.lymphNodes,
        abdominalExam: abdominalExam ?? this.abdominalExam,
        dermatologicalExam: dermatologicalExam ?? this.dermatologicalExam,
        musculoskeletalExam: musculoskeletalExam ?? this.musculoskeletalExam,
        otherPhysicalExam: otherPhysicalExam ?? this.otherPhysicalExam,
        suspectedDiagnoses: suspectedDiagnoses ?? this.suspectedDiagnoses,
        confirmedDiagnoses: confirmedDiagnoses ?? this.confirmedDiagnoses,
        differentialDiagnoses:
            differentialDiagnoses ?? this.differentialDiagnoses,
        examInterpretation: examInterpretation ?? this.examInterpretation,
        treatmentPlan: treatmentPlan ?? this.treatmentPlan,
        prescriptions: prescriptions ?? this.prescriptions,
        recommendations: recommendations ?? this.recommendations,
        examRequests: examRequests ?? this.examRequests,
        followUpNeeded: followUpNeeded ?? this.followUpNeeded,
        followUpDate:
            clearFollowUpDate ? null : (followUpDate ?? this.followUpDate),
        version: version ?? this.version,
        visibleToTutor: visibleToTutor ?? this.visibleToTutor,
        revisions: revisions ?? this.revisions,
        createdAt: createdAt,
        updatedAt: updatedAt ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'organizationId': organizationId,
        'patientId': patientId,
        'tutorId': tutorId,
        'attendedAt': attendedAt.toIso8601String(),
        'veterinarianName': veterinarianName,
        'veterinarianCrmv': veterinarianCrmv,
        'modality': modality.name,
        'status': status.name,
        'chiefComplaint': chiefComplaint,
        'historyPresentIllness': historyPresentIllness,
        'pastMedicalHistory': pastMedicalHistory,
        'dietNotes': dietNotes,
        'vaccinationNotes': vaccinationNotes,
        'dewormingNotes': dewormingNotes,
        'ectoparasiteNotes': ectoparasiteNotes,
        'additionalAnamnesis': additionalAnamnesis,
        'weightKg': weightKg,
        'heartRateBpm': heartRateBpm,
        'respiratoryRateMpm': respiratoryRateMpm,
        'temperatureC': temperatureC,
        'capillaryRefillSec': capillaryRefillSec,
        'mucousMembranes': mucousMembranes,
        'hydrationStatus': hydrationStatus,
        'lymphNodes': lymphNodes,
        'abdominalExam': abdominalExam,
        'dermatologicalExam': dermatologicalExam,
        'musculoskeletalExam': musculoskeletalExam,
        'otherPhysicalExam': otherPhysicalExam,
        'suspectedDiagnoses': suspectedDiagnoses,
        'confirmedDiagnoses': confirmedDiagnoses,
        'differentialDiagnoses': differentialDiagnoses,
        'examInterpretation': examInterpretation,
        'treatmentPlan': treatmentPlan,
        'prescriptions': prescriptions.map((e) => e.toJson()).toList(),
        'recommendations': recommendations,
        'examRequests': examRequests,
        'followUpNeeded': followUpNeeded,
        'followUpDate': followUpDate?.toIso8601String(),
        'version': version,
        'visibleToTutor': visibleToTutor,
        'revisions': revisions.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MedicalRecord.fromJson(Map<String, dynamic> json) => MedicalRecord(
        id: json['id'] as String,
        organizationId: json['organizationId'] as String? ?? 'org-1',
        patientId: json['patientId'] as String,
        tutorId: json['tutorId'] as String,
        attendedAt: DateTime.tryParse(json['attendedAt'] as String? ?? '') ??
            DateTime.now(),
        veterinarianName: json['veterinarianName'] as String? ?? '',
        veterinarianCrmv: json['veterinarianCrmv'] as String? ?? '',
        modality: AttendanceModality.fromName(json['modality'] as String?),
        status: RecordStatus.fromName(json['status'] as String?),
        chiefComplaint: json['chiefComplaint'] as String? ?? '',
        historyPresentIllness: json['historyPresentIllness'] as String? ?? '',
        pastMedicalHistory: json['pastMedicalHistory'] as String? ?? '',
        dietNotes: json['dietNotes'] as String? ?? '',
        vaccinationNotes: json['vaccinationNotes'] as String? ?? '',
        dewormingNotes: json['dewormingNotes'] as String? ?? '',
        ectoparasiteNotes: json['ectoparasiteNotes'] as String? ?? '',
        additionalAnamnesis: json['additionalAnamnesis'] as String? ?? '',
        weightKg: (json['weightKg'] as num?)?.toDouble(),
        heartRateBpm: (json['heartRateBpm'] as num?)?.toInt(),
        respiratoryRateMpm: (json['respiratoryRateMpm'] as num?)?.toInt(),
        temperatureC: (json['temperatureC'] as num?)?.toDouble(),
        capillaryRefillSec: (json['capillaryRefillSec'] as num?)?.toDouble(),
        mucousMembranes: json['mucousMembranes'] as String? ?? '',
        hydrationStatus: json['hydrationStatus'] as String? ?? '',
        lymphNodes: json['lymphNodes'] as String? ?? '',
        abdominalExam: json['abdominalExam'] as String? ?? '',
        dermatologicalExam: json['dermatologicalExam'] as String? ?? '',
        musculoskeletalExam: json['musculoskeletalExam'] as String? ?? '',
        otherPhysicalExam: json['otherPhysicalExam'] as String? ?? '',
        suspectedDiagnoses: json['suspectedDiagnoses'] as String? ?? '',
        confirmedDiagnoses: json['confirmedDiagnoses'] as String? ?? '',
        differentialDiagnoses: json['differentialDiagnoses'] as String? ?? '',
        examInterpretation: json['examInterpretation'] as String? ?? '',
        treatmentPlan: json['treatmentPlan'] as String? ?? '',
        prescriptions: (json['prescriptions'] as List? ?? const [])
            .map((e) => PrescriptionItem.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList(),
        recommendations: json['recommendations'] as String? ?? '',
        examRequests: json['examRequests'] as String? ?? '',
        followUpNeeded: json['followUpNeeded'] as bool? ?? false,
        followUpDate: json['followUpDate'] != null
            ? DateTime.tryParse(json['followUpDate'] as String)
            : null,
        version: json['version'] as int? ?? 1,
        visibleToTutor: json['visibleToTutor'] as bool? ?? true,
        revisions: (json['revisions'] as List? ?? const [])
            .map((e) => MedicalRecordRevision.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList(),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class AttachmentItem {
  const AttachmentItem({
    required this.id,
    required this.organizationId,
    required this.patientId,
    this.medicalRecordId,
    required this.category,
    required this.title,
    this.description = '',
    required this.capturedAt,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    this.dataBase64,
    this.visibleToTutor = false,
  });

  final String id;
  final String organizationId;
  final String patientId;
  final String? medicalRecordId;
  final AttachmentCategory category;
  final String title;
  final String description;
  final DateTime capturedAt;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final String? dataBase64;
  final bool visibleToTutor;

  bool get isImage => mimeType.startsWith('image/');
  bool get isPdf => mimeType == 'application/pdf';

  AttachmentItem copyWith({
    String? title,
    String? description,
    AttachmentCategory? category,
    DateTime? capturedAt,
    bool? visibleToTutor,
  }) =>
      AttachmentItem(
        id: id,
        organizationId: organizationId,
        patientId: patientId,
        medicalRecordId: medicalRecordId,
        category: category ?? this.category,
        title: title ?? this.title,
        description: description ?? this.description,
        capturedAt: capturedAt ?? this.capturedAt,
        fileName: fileName,
        mimeType: mimeType,
        sizeBytes: sizeBytes,
        dataBase64: dataBase64,
        visibleToTutor: visibleToTutor ?? this.visibleToTutor,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'organizationId': organizationId,
        'patientId': patientId,
        'medicalRecordId': medicalRecordId,
        'category': category.name,
        'title': title,
        'description': description,
        'capturedAt': capturedAt.toIso8601String(),
        'fileName': fileName,
        'mimeType': mimeType,
        'sizeBytes': sizeBytes,
        'dataBase64': dataBase64,
        'visibleToTutor': visibleToTutor,
      };

  factory AttachmentItem.fromJson(Map<String, dynamic> json) => AttachmentItem(
        id: json['id'] as String,
        organizationId: json['organizationId'] as String? ?? 'org-1',
        patientId: json['patientId'] as String,
        medicalRecordId: json['medicalRecordId'] as String?,
        category: AttachmentCategory.fromName(json['category'] as String?),
        title: json['title'] as String? ?? 'Arquivo',
        description: json['description'] as String? ?? '',
        capturedAt: DateTime.tryParse(json['capturedAt'] as String? ?? '') ??
            DateTime.now(),
        fileName: json['fileName'] as String? ?? 'arquivo',
        mimeType: json['mimeType'] as String? ?? 'application/octet-stream',
        sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
        dataBase64: json['dataBase64'] as String?,
        visibleToTutor: json['visibleToTutor'] as bool? ?? false,
      );
}

class VaccinationItem {
  const VaccinationItem({
    required this.id,
    required this.patientId,
    required this.vaccineName,
    required this.manufacturer,
    required this.batchNumber,
    required this.appliedAt,
    this.nextDueAt,
    this.doseLabel = 'Dose única',
    this.route = 'Subcutânea (SC)',
    required this.veterinarianName,
    this.notes = '',
  });

  final String id;
  final String patientId;
  final String vaccineName;
  final String manufacturer;
  final String batchNumber;
  final DateTime appliedAt;
  final DateTime? nextDueAt;
  final String doseLabel;
  final String route;
  final String veterinarianName;
  final String notes;

  bool get isOverdue =>
      nextDueAt != null && nextDueAt!.isBefore(DateTime.now());

  bool get isDueSoon =>
      nextDueAt != null &&
      !isOverdue &&
      nextDueAt!.difference(DateTime.now()).inDays <= 30;

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'vaccineName': vaccineName,
        'manufacturer': manufacturer,
        'batchNumber': batchNumber,
        'appliedAt': appliedAt.toIso8601String(),
        'nextDueAt': nextDueAt?.toIso8601String(),
        'doseLabel': doseLabel,
        'route': route,
        'veterinarianName': veterinarianName,
        'notes': notes,
      };

  factory VaccinationItem.fromJson(Map<String, dynamic> json) =>
      VaccinationItem(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        vaccineName: json['vaccineName'] as String? ?? '',
        manufacturer: json['manufacturer'] as String? ?? '',
        batchNumber: json['batchNumber'] as String? ?? '',
        appliedAt: DateTime.tryParse(json['appliedAt'] as String? ?? '') ??
            DateTime.now(),
        nextDueAt: json['nextDueAt'] != null
            ? DateTime.tryParse(json['nextDueAt'] as String)
            : null,
        doseLabel: json['doseLabel'] as String? ?? '',
        route: json['route'] as String? ?? '',
        veterinarianName: json['veterinarianName'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      );
}

class ParasiteControlItem {
  const ParasiteControlItem({
    required this.id,
    required this.patientId,
    required this.isEndoparasite,
    required this.productName,
    required this.activeIngredient,
    required this.administeredAt,
    this.nextDueAt,
    this.dosage = '',
    this.weightKg,
    this.protectionDays,
    this.notes = '',
  });

  final String id;
  final String patientId;
  final bool isEndoparasite;
  final String productName;
  final String activeIngredient;
  final DateTime administeredAt;
  final DateTime? nextDueAt;
  final String dosage;
  final double? weightKg;
  final int? protectionDays;
  final String notes;

  bool get isDueOrOverdue =>
      nextDueAt != null &&
      nextDueAt!.difference(DateTime.now()).inDays <= 15;

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'isEndoparasite': isEndoparasite,
        'productName': productName,
        'activeIngredient': activeIngredient,
        'administeredAt': administeredAt.toIso8601String(),
        'nextDueAt': nextDueAt?.toIso8601String(),
        'dosage': dosage,
        'weightKg': weightKg,
        'protectionDays': protectionDays,
        'notes': notes,
      };

  factory ParasiteControlItem.fromJson(Map<String, dynamic> json) =>
      ParasiteControlItem(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        isEndoparasite: json['isEndoparasite'] as bool? ?? true,
        productName: json['productName'] as String? ?? '',
        activeIngredient: json['activeIngredient'] as String? ?? '',
        administeredAt:
            DateTime.tryParse(json['administeredAt'] as String? ?? '') ??
                DateTime.now(),
        nextDueAt: json['nextDueAt'] != null
            ? DateTime.tryParse(json['nextDueAt'] as String)
            : null,
        dosage: json['dosage'] as String? ?? '',
        weightKg: (json['weightKg'] as num?)?.toDouble(),
        protectionDays: (json['protectionDays'] as num?)?.toInt(),
        notes: json['notes'] as String? ?? '',
      );
}

class AppointmentItem {
  const AppointmentItem({
    required this.id,
    required this.patientId,
    required this.tutorId,
    required this.type,
    required this.status,
    required this.modality,
    required this.startsAt,
    required this.endsAt,
    this.visitAddress = '',
    this.notes = '',
  });

  final String id;
  final String patientId;
  final String tutorId;
  final AppointmentType type;
  final AppointmentStatus status;
  final AttendanceModality modality;
  final DateTime startsAt;
  final DateTime endsAt;
  final String visitAddress;
  final String notes;

  AppointmentItem copyWith({
    AppointmentType? type,
    AppointmentStatus? status,
    AttendanceModality? modality,
    DateTime? startsAt,
    DateTime? endsAt,
    String? visitAddress,
    String? notes,
  }) =>
      AppointmentItem(
        id: id,
        patientId: patientId,
        tutorId: tutorId,
        type: type ?? this.type,
        status: status ?? this.status,
        modality: modality ?? this.modality,
        startsAt: startsAt ?? this.startsAt,
        endsAt: endsAt ?? this.endsAt,
        visitAddress: visitAddress ?? this.visitAddress,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'tutorId': tutorId,
        'type': type.name,
        'status': status.name,
        'modality': modality.name,
        'startsAt': startsAt.toIso8601String(),
        'endsAt': endsAt.toIso8601String(),
        'visitAddress': visitAddress,
        'notes': notes,
      };

  factory AppointmentItem.fromJson(Map<String, dynamic> json) =>
      AppointmentItem(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        tutorId: json['tutorId'] as String,
        type: AppointmentType.fromName(json['type'] as String?),
        status: AppointmentStatus.fromName(json['status'] as String?),
        modality: AttendanceModality.fromName(json['modality'] as String?),
        startsAt: DateTime.tryParse(json['startsAt'] as String? ?? '') ??
            DateTime.now(),
        endsAt: DateTime.tryParse(json['endsAt'] as String? ?? '') ??
            DateTime.now().add(const Duration(minutes: 45)),
        visitAddress: json['visitAddress'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      );
}

class TimelineEvent {
  const TimelineEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.occurredAt,
    this.badge,
    this.referenceId,
  });

  final String id;
  final TimelineEventType type;
  final String title;
  final String subtitle;
  final DateTime occurredAt;
  final String? badge;
  final String? referenceId;
}
