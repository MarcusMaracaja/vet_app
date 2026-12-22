import 'package:flutter_test/flutter_test.dart';
import 'package:vet_core/vet_core.dart';

void main() {
  test('MedicalRecord serializa e desserializa com prescrições e revisões', () {
    final now = DateTime(2026, 12, 22, 10, 0);
    final record = MedicalRecord(
      id: 'rec-test',
      organizationId: 'org-1',
      patientId: 'pet-1',
      tutorId: 'tutor-1',
      attendedAt: now,
      veterinarianName: 'Dra. Marina Costa',
      veterinarianCrmv: 'CRMV-SP 48219',
      chiefComplaint: 'Prurido ventral',
      confirmedDiagnoses: 'Dermatite Atópica',
      weightKg: 14.5,
      prescriptions: const [
        PrescriptionItem(
          medication: 'Oclacitinib',
          dosage: '1 comp',
          route: 'Oral',
          frequency: '12/12h',
          duration: '14 dias',
        ),
      ],
      version: 2,
      createdAt: now,
      updatedAt: now,
    );

    final decoded = MedicalRecord.fromJson(record.toJson());
    expect(decoded.id, 'rec-test');
    expect(decoded.version, 2);
    expect(decoded.prescriptions.length, 1);
    expect(decoded.prescriptions.first.medication, 'Oclacitinib');
  });

  test('VetPdfService gera PDF válido para o prontuário', () async {
    final now = DateTime(2026, 12, 22, 10, 0);
    const vet = VetProfile(
      id: 'v1',
      organizationId: 'o1',
      clinicName: 'VetDomiciliar Care',
      fullName: 'Dra. Marina Costa',
      crmvNumber: '48219',
      crmvUf: 'SP',
      specialty: 'Clínica',
      phone: '(11) 98765-4321',
      email: 'vet@teste.com',
    );
    final tutor = Tutor(
      id: 't1',
      organizationId: 'o1',
      fullName: 'Carlos Almeida',
      cpf: '123.456.789-00',
      phone: '',
      whatsapp: '(11) 99999-0000',
      email: '',
      address: 'Rua A, 10',
      cep: '01000-000',
      city: 'São Paulo',
      state: 'SP',
      notes: '',
      createdAt: now,
    );
    final pet = Patient(
      id: 'p1',
      organizationId: 'o1',
      tutorId: 't1',
      name: 'Thor',
      species: AnimalSpecies.canine,
      breed: 'Golden',
      sex: AnimalSex.male,
      weightKg: 31.4,
      createdAt: now,
    );
    final rec = MedicalRecord(
      id: 'r1',
      organizationId: 'o1',
      patientId: 'p1',
      tutorId: 't1',
      attendedAt: now,
      veterinarianName: vet.fullName,
      veterinarianCrmv: vet.crmvFormatted,
      chiefComplaint: 'Prurido',
      confirmedDiagnoses: 'Dermatite',
      createdAt: now,
      updatedAt: now,
    );

    final bytes = await VetPdfService.buildMedicalRecordPdf(
      vet: vet,
      tutor: tutor,
      patient: pet,
      record: rec,
    );
    expect(bytes.length, greaterThan(500));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
