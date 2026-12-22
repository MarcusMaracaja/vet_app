enum AnimalSpecies {
  canine('Canino', 'Cão'),
  feline('Felino', 'Gato'),
  avian('Ave', 'Ave'),
  exotic('Exótico', 'Exótico'),
  equine('Equino', 'Equino'),
  other('Outro', 'Outro');

  const AnimalSpecies(this.label, this.shortLabel);
  final String label;
  final String shortLabel;

  static AnimalSpecies fromName(String? value) =>
      AnimalSpecies.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AnimalSpecies.canine,
      );
}

enum AnimalSex {
  male('Macho'),
  female('Fêmea'),
  unknown('Não informado');

  const AnimalSex(this.label);
  final String label;

  static AnimalSex fromName(String? value) => AnimalSex.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AnimalSex.unknown,
      );
}

enum ReproductiveStatus {
  intact('Inteiro(a)'),
  neutered('Castrado (Orquiectomizado)'),
  spayed('Castrada (Ovariohisterectomizada)'),
  unknown('Não informado');

  const ReproductiveStatus(this.label);
  final String label;

  static ReproductiveStatus fromName(String? value) =>
      ReproductiveStatus.values.firstWhere(
        (e) => e.name == value,
        orElse: () => ReproductiveStatus.unknown,
      );
}

enum AttendanceModality {
  homeVisit('Atendimento Domiciliar'),
  clinic('Clínica / Consultório'),
  telemedicine('Teleorientação'),
  other('Outro');

  const AttendanceModality(this.label);
  final String label;

  static AttendanceModality fromName(String? value) =>
      AttendanceModality.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AttendanceModality.homeVisit,
      );
}

enum RecordStatus {
  draft('Rascunho'),
  finalized('Finalizado');

  const RecordStatus(this.label);
  final String label;

  static RecordStatus fromName(String? value) => RecordStatus.values.firstWhere(
        (e) => e.name == value,
        orElse: () => RecordStatus.draft,
      );
}

enum AppointmentType {
  consultation('Consulta'),
  followUp('Retorno'),
  vaccination('Vacinação'),
  procedure('Procedimento'),
  sampleCollection('Coleta de exames'),
  monitoring('Acompanhamento'),
  other('Outros');

  const AppointmentType(this.label);
  final String label;

  static AppointmentType fromName(String? value) =>
      AppointmentType.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AppointmentType.consultation,
      );
}

enum AppointmentStatus {
  scheduled('Agendado'),
  confirmed('Confirmado'),
  completed('Realizado'),
  cancelled('Cancelado'),
  noShow('Não compareceu');

  const AppointmentStatus(this.label);
  final String label;

  static AppointmentStatus fromName(String? value) =>
      AppointmentStatus.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AppointmentStatus.scheduled,
      );
}

enum AttachmentCategory {
  photo('Fotografia Clínica'),
  labPdf('Exame Laboratorial (PDF)'),
  hemogram('Hemograma'),
  biochemistry('Exame Bioquímico'),
  report('Laudo'),
  xray('Radiografia'),
  ultrasound('Ultrassonografia'),
  video('Vídeo'),
  prescription('Receita'),
  other('Outro Documento');

  const AttachmentCategory(this.label);
  final String label;

  bool get isImageFriendly =>
      this == AttachmentCategory.photo ||
      this == AttachmentCategory.xray ||
      this == AttachmentCategory.ultrasound;

  static AttachmentCategory fromName(String? value) =>
      AttachmentCategory.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AttachmentCategory.photo,
      );
}

enum TimelineEventType {
  consultation('Consulta'),
  vaccination('Vacinação'),
  endoparasite('Vermifugação'),
  ectoparasite('Ectoparasitas'),
  attachment('Anexo / Exame'),
  appointment('Agendamento / Retorno');

  const TimelineEventType(this.label);
  final String label;
}
