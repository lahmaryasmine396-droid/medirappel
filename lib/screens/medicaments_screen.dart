import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/medicament.dart';
import '../providers/medicament_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/med_helpers.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';

class MedicamentsScreen extends StatefulWidget {
  const MedicamentsScreen({super.key});

  @override
  State<MedicamentsScreen> createState() => _MedicamentsScreenState();
}

class _MedicamentsScreenState extends State<MedicamentsScreen> {
  String _filtre = 'Tous'; // Tous, Actifs, Stock faible, Expiration
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Medicament> _appliquerFiltre(List<Medicament> source) {
    switch (_filtre) {
      case 'Actifs':
        return source.where((m) => !m.isExpired && !m.isFinished).toList();
      case 'Stock faible':
        return source.where((m) => m.isStockAlert).toList();
      case 'Expiration':
        return source.where((m) => m.isExpired || m.isExpiringSoon).toList();
      default:
        return source;
    }
  }

  Widget _badge(String texte, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            texte,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MedicamentProvider>();
    final meds = _appliquerFiltre(p.medicaments);

    return Scaffold(
      appBar: AppBar(title: const Text('Mes médicaments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher par nom ou dosage (ex: Para, 500)...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          p.rechercher('');
                        },
                      )
                    : null,
              ),
              onChanged: (t) => p.rechercher(t),
            ),
          ),
          // Filtres (Section 29.2)
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final label in [
                  'Tous',
                  'Actifs',
                  'Stock faible',
                  'Expiration'
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _filtre == label,
                      selectedColor: AppColors.primary.withValues(alpha: 0.16),
                      labelStyle: TextStyle(
                        fontWeight: _filtre == label
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: _filtre == label ? AppColors.primary : null,
                      ),
                      onSelected: (sel) {
                        if (sel) setState(() => _filtre = label);
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: meds.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 44,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.12),
                            child: const Icon(Icons.medication_outlined,
                                size: 44, color: AppColors.primary),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Aucun médicament trouvé',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ajoutez un traitement ou modifiez votre recherche.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 96),
                    itemCount: meds.length,
                    itemBuilder: (context, i) {
                      final m = meds[i];
                      final medColor = Color(m.colorValue);
                      final aPhoto = !kIsWeb &&
                          m.photoPath != null &&
                          File(m.photoPath!).existsSync();
                      final estJours = p.estimerJoursStockRestants(m);

                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetailScreen(medicamentId: m.id!),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    aPhoto
                                        ? ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            child: Image.file(
                                              File(m.photoPath!),
                                              width: 56,
                                              height: 56,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : Container(
                                            width: 56,
                                            height: 56,
                                            decoration: BoxDecoration(
                                              color: medColor
                                                  .withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Icon(
                                              MedFormHelper.iconFor(m.forme),
                                              size: 28,
                                              color: medColor,
                                            ),
                                          ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${m.nom} ${m.dosage}'.trim(),
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            m.forme,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right_rounded,
                                        color: Colors.grey),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    if (m.isStockEmpty)
                                      _badge('Stock épuisé', AppColors.danger,
                                          Icons.error_outline_rounded)
                                    else if (m.isStockLow)
                                      _badge(
                                          'Stock faible : ${m.stock}',
                                          AppColors.warning,
                                          Icons.warning_amber_rounded)
                                    else
                                      _badge('Stock : ${m.stock}', medColor,
                                          Icons.inventory_2_outlined),
                                    if (estJours != null && !m.isStockEmpty)
                                      _badge(
                                          '~$estJours j restants',
                                          AppColors.info,
                                          Icons.timelapse_rounded),
                                    if (m.isExpired)
                                      _badge('Expiré', AppColors.danger,
                                          Icons.event_busy_rounded)
                                    else if (m.isExpiringSoon)
                                      _badge(
                                          'Expire dans ${m.daysUntilExpiration}j',
                                          AppColors.warning,
                                          Icons.hourglass_bottom_rounded),
                                  ],
                                ),
                              ],
                            ),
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
