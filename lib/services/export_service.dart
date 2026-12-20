import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as pth;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/prise.dart';
import 'database_service.dart';

class ExportService {
  ExportService._();
  static final ExportService instance = ExportService._();

  String _statutLabel(StatutPrise s) {
    switch (s) {
      case StatutPrise.pris:
        return 'Pris';
      case StatutPrise.manque:
        return 'Manqué';
      case StatutPrise.reporte:
        return 'Reporté';
      case StatutPrise.ignore:
        return 'Ignoré';
      case StatutPrise.aVenir:
        return 'À venir';
    }
  }

  /// Section 29.4 : Exportation de l'historique des prises au format PDF
  Future<void> exporterHistoriquePdf({
    required List<Prise> prises,
    required String Function(Prise) getNomMed,
  }) async {
    final doc = pw.Document();
    final now = DateTime.now();
    final dateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    final total = prises.length;
    final prisCount = prises.where((p) => p.statut == StatutPrise.pris).length;
    final manqueCount =
        prises.where((p) => p.statut == StatutPrise.manque).length;
    final taux = total == 0 ? 0 : ((prisCount * 100) / total).round();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#0B7A5C'),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'MediRappel - Historique des prises',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Rapport généré le $dateStr',
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  'Observance : $taux%',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _statBox('Total prises', '$total'),
              _statBox('Prises effectuées', '$prisCount'),
              _statBox('Prises manquées', '$manqueCount'),
            ],
          ),
          pw.SizedBox(height: 20),
          if (prises.isEmpty)
            pw.Center(
              child: pw.Text('Aucune prise enregistrée dans l\'historique.'),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#0B7A5C'),
              ),
              cellPadding: const pw.EdgeInsets.all(8),
              headers: ['Date', 'Heure', 'Médicament', 'Qté', 'Statut'],
              data: prises.map((p) {
                final d = p.datePrevue;
                final date =
                    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
                final heure =
                    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
                return [
                  date,
                  heure,
                  getNomMed(p),
                  '${p.quantitePrise}',
                  _statutLabel(p.statut),
                ];
              }).toList(),
            ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Remarque : MediRappel est un outil d\'organisation et de rappel. Il ne remplace pas l\'avis d\'un médecin ou d\'un pharmacien.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => doc.save(),
      name: 'MediRappel_Historique_${now.year}_${now.month}_${now.day}.pdf',
    );
  }

  pw.Widget _statBox(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        children: [
          pw.Text(value,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 2),
          pw.Text(label,
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        ],
      ),
    );
  }

  /// Section 29.5 : Sauvegarde locale JSON
  Future<String> sauvegarderDonneesLocales() async {
    final data = await DatabaseService.instance.exportAllData();
    final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
    final dir = await getApplicationDocumentsDirectory();
    final file = File(pth.join(dir.path, 'medirappel_backup.json'));
    await file.writeAsString(jsonStr);
    return file.path;
  }

  Future<bool> backupExiste() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(pth.join(dir.path, 'medirappel_backup.json'));
    return file.exists();
  }

  /// Section 29.5 & R13 : Restauration locale JSON
  Future<void> restaurerDonneesLocales() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(pth.join(dir.path, 'medirappel_backup.json'));
    if (!await file.exists()) {
      throw Exception('Aucune sauvegarde locale trouvée.');
    }
    final content = await file.readAsString();
    final data = jsonDecode(content) as Map<String, dynamic>;
    await DatabaseService.instance.importAllData(data);
  }
}
