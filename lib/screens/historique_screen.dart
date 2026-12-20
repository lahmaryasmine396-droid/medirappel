import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/medicament.dart';
import '../models/prise.dart';
import '../providers/medicament_provider.dart';
import '../services/export_service.dart';
import '../theme/app_theme.dart';
import '../widgets/med_helpers.dart';

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  int? _filtreMed;
  StatutPrise? _filtreStatut;
  List<Prise> _prises = [];
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final p = context.read<MedicamentProvider>();
    final h = await p.historique(medicamentId: _filtreMed);
    if (!mounted) return;
    setState(() {
      _prises = h.where((x) => x.statut != StatutPrise.aVenir).toList();
      _chargement = false;
    });
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} • '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MedicamentProvider>();
    final List<Medicament> meds = p.medicaments;

    String nomMed(Prise prise) {
      final m = p.medicamentSync(prise.medicamentId);
      return m?.nom ?? prise.medicamentNom ?? 'Médicament';
    }

    final filtered = _filtreStatut == null
        ? _prises
        : _prises.where((x) => x.statut == _filtreStatut).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        actions: [
          IconButton(
            tooltip: 'Exporter en PDF',
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () async {
              await ExportService.instance.exporterHistoriquePdf(
                prises: filtered,
                getNomMed: nomMed,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: DropdownButtonFormField<int?>(
              initialValue: _filtreMed,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.filter_list_rounded),
                hintText: 'Filtrer par médicament',
              ),
              items: [
                const DropdownMenuItem<int?>(
                    value: null, child: Text('Tous les médicaments')),
                for (final m in meds)
                  DropdownMenuItem<int?>(value: m.id, child: Text(m.nom)),
              ],
              onChanged: (v) {
                setState(() => _filtreMed = v);
                _charger();
              },
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Tous'),
                    selected: _filtreStatut == null,
                    onSelected: (v) {
                      if (v) setState(() => _filtreStatut = null);
                    },
                  ),
                ),
                for (final entry in {
                  StatutPrise.pris: 'Pris',
                  StatutPrise.reporte: 'Reporté',
                  StatutPrise.manque: 'Manqué',
                  StatutPrise.ignore: 'Ignoré',
                }.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(entry.value),
                      selected: _filtreStatut == entry.key,
                      onSelected: (v) {
                        if (v) setState(() => _filtreStatut = entry.key);
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _chargement
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.history_toggle_off_rounded,
                                size: 52, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            const Text('Aucune prise dans l\'historique',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 4, bottom: 90),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final prise = filtered[i];
                          final med = p.medicamentSync(prise.medicamentId);
                          final medColor = med != null
                              ? Color(med.colorValue)
                              : AppColors.primary;

                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              leading: CircleAvatar(
                                backgroundColor:
                                    medColor.withValues(alpha: 0.14),
                                child: Icon(
                                  MedFormHelper.iconFor(
                                      med?.forme ?? 'Comprimé'),
                                  color: medColor,
                                ),
                              ),
                              title: Text(
                                nomMed(prise),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 16),
                              ),
                              subtitle: Text(
                                '${_fmt(prise.datePrevue)}  •  Qté : ${prise.quantitePrise}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: StatusBadge(
                                statut: prise.statut,
                                nbReports: prise.nbReports,
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
