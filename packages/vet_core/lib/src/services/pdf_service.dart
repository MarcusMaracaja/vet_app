import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/vet_models.dart';
import '../utils/formatters.dart';

class VetPdfService {
  static Future<Uint8List> buildMedicalRecordPdf({
    required VetProfile vet,
    required Tutor tutor,
    required Patient patient,
    required MedicalRecord record,
  }) async {
    final doc = pw.Document();
    final teal = PdfColor.fromHex('#0F766E');
    final lightBg = PdfColor.fromHex('#F1F5F9');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: teal,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      vet.clinicName,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      '${vet.fullName} | ${vet.crmvFormatted}',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'PRONTUÁRIO CLÍNICO',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Versão v${record.version} | ${VetFormatters.dateTime(record.attendedAt)}',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: lightBg,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'IDENTIFICAÇÃO DO PACIENTE E TUTOR',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 10,
                    color: teal,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Paciente: ${patient.name} (${patient.species.label} | ${patient.breed.isEmpty ? 'SRD' : patient.breed} | ${patient.sex.label} | ${patient.ageDisplay})',
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.Text(
                  'Tutor: ${tutor.fullName} | CPF: ${tutor.cpf.isEmpty ? '-' : tutor.cpf} | Tel: ${tutor.whatsapp.isEmpty ? tutor.phone : tutor.whatsapp}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.Text(
                  'Modalidade: ${record.modality.label} | Responsável: ${record.veterinarianName} (${record.veterinarianCrmv})',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          _section('1. ANAMNESE', teal, [
            _line('Queixa principal', record.chiefComplaint),
            _line('Histórico da doença atual', record.historyPresentIllness),
            _line('Histórico clínico anterior', record.pastMedicalHistory),
            _line('Alimentação', record.dietNotes),
            _line('Vacinação / Parasitas',
                '${record.vaccinationNotes} ${record.dewormingNotes} ${record.ectoparasiteNotes}'.trim()),
          ]),
          _section('2. EXAME FÍSICO', teal, [
            _line(
              'Parâmetros vitais',
              [
                if (record.weightKg != null) 'Peso: ${VetFormatters.weight(record.weightKg)}',
                if (record.temperatureC != null) 'Temp: ${record.temperatureC} °C',
                if (record.heartRateBpm != null) 'FC: ${record.heartRateBpm} bpm',
                if (record.respiratoryRateMpm != null) 'FR: ${record.respiratoryRateMpm} mpm',
                if (record.capillaryRefillSec != null) 'TPC: ${record.capillaryRefillSec} s',
              ].join(' | '),
            ),
            _line('Mucosas / Hidratação',
                '${record.mucousMembranes} ${record.hydrationStatus}'.trim()),
            _line('Linfonodos', record.lymphNodes),
            _line('Avaliação abdominal', record.abdominalExam),
            _line('Avaliação dermatológica', record.dermatologicalExam),
            _line('Avaliação musculoesquelética', record.musculoskeletalExam),
            _line('Outras observações', record.otherPhysicalExam),
          ]),
          _section('3. AVALIAÇÃO CLÍNICA', teal, [
            _line('Suspeitas diagnósticas', record.suspectedDiagnoses),
            _line('Diagnóstico estabelecido', record.confirmedDiagnoses),
            _line('Diagnósticos diferenciais', record.differentialDiagnoses),
            _line('Interpretação de exames', record.examInterpretation),
          ]),
          _section('4. CONDUTA E PRESCRIÇÃO', teal, [
            _line('Tratamento instituído', record.treatmentPlan),
            if (record.prescriptions.isNotEmpty)
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Medicamentos prescritos:',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  ...record.prescriptions.map(
                    (p) => pw.Padding(
                      padding: const pw.EdgeInsets.only(left: 8, top: 3),
                      child: pw.Text(
                        '- ${p.medication} - ${p.dosage} (${p.route}) | ${p.frequency} por ${p.duration}${p.notes.isNotEmpty ? ' - ${p.notes}' : ''}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ),
            _line('Recomendações', record.recommendations),
            _line('Solicitação de exames', record.examRequests),
            if (record.followUpNeeded)
              _line('Retorno previsto', VetFormatters.date(record.followUpDate)),
          ]),
          pw.SizedBox(height: 28),
          pw.Center(
            child: pw.Column(
              children: [
                pw.Container(width: 220, height: 0.8, color: PdfColors.grey700),
                pw.SizedBox(height: 4),
                pw.Text(
                  '${record.veterinarianName} | ${record.veterinarianCrmv}',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Documento emitido digitalmente em ${VetFormatters.dateTime(DateTime.now())}',
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _section(
    String title,
    PdfColor color,
    List<pw.Widget> children,
  ) {
    final visible = children.where((w) => w is! pw.SizedBox || w.height != 0).toList();
    if (visible.isEmpty) return pw.SizedBox.shrink();
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
          pw.Divider(color: color, thickness: 0.6),
          ...visible,
        ],
      ),
    );
  }

  static pw.Widget _line(String label, String value) {
    if (value.trim().isEmpty) return pw.SizedBox(height: 0);
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.RichText(
        text: pw.TextSpan(
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.black),
          children: [
            pw.TextSpan(
              text: '$label: ',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.TextSpan(text: value.trim()),
          ],
        ),
      ),
    );
  }
}
