import 'dart:typed_data';
import 'package:checklist/screens/admin_reports_screen.dart'; // Importa a classe Submission
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfExportService {
  Future<Uint8List> createPdf(List<Submission> submissions) async {
    final pdf = pw.Document();

    final font = await PdfGoogleFonts.robotoRegular();
    final boldFont = await PdfGoogleFonts.robotoBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        header: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.center,
            margin: const pw.EdgeInsets.only(bottom: 20.0),
            child: pw.Column(
              children: [
                pw.Text('Relatório de Checklists', style: pw.TextStyle(font: boldFont, fontSize: 24)),
                pw.Text(
                  'Emitido em: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                  style: pw.TextStyle(font: font, fontSize: 12),
                ),
              ],
            ),
          );
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 10.0),
            child: pw.Text(
              'Página ${context.pageNumber} de ${context.pagesCount}',
              style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey),
            ),
          );
        },
        build: (pw.Context context) {
          return [
            pw.Table.fromTextArray(
              // **CABEÇALHOS ALTERADOS AQUI**
              headers: ['Data', 'Veículo', 'Colaborador', 'Problemas Reportados'],
              cellStyle: pw.TextStyle(font: font, fontSize: 10),
              headerStyle: pw.TextStyle(font: boldFont, fontSize: 12, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
              // Ajusta a largura das colunas para dar mais espaço à última
              columnWidths: {
                0: const pw.FlexColumnWidth(1.5),
                1: const pw.FlexColumnWidth(2.5),
                2: const pw.FlexColumnWidth(2),
                3: const pw.FlexColumnWidth(4), // Coluna de problemas mais larga
              },
              data: submissions.map((sub) {
                // **LÓGICA MELHORADA AQUI**
                // Filtra itens com problema e inclui as suas notas
                final problemItemsText = sub.items.entries
                    .where((entry) => (entry.value as Map)['status'] == 'problema')
                    .map((entry) {
                      final itemName = entry.key;
                      final notes = (entry.value as Map)['notes'] ?? '';
                      // Se houver uma nota, adiciona-a. Senão, mostra só o nome do item.
                      return notes.isNotEmpty ? '- $itemName: $notes' : '- $itemName';
                    })
                    .join('\n'); // Junta cada problema numa nova linha

                return [
                  DateFormat('dd/MM/yy HH:mm').format(sub.submissionDate),
                  '${sub.vehicleName}\n(${sub.vehicleLicensePlate})',
                  sub.userDisplayName, // <-- Já está a usar o apelido (displayName)
                  problemItemsText.isEmpty ? 'Nenhum' : problemItemsText,
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }
}