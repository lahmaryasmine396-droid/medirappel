import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/horaire.dart';
import '../models/medicament.dart';
import '../providers/medicament_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/med_helpers.dart';
import 'add_edit_screen.dart';

class DetailScreen extends StatefulWidget {
  final int medicamentId;
  const DetailScreen({super.key, required this.medicamentId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Medicament? _m;
  List<Horaire> _horaires = [];
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final p = context.read<MedicamentProvider>();
    final m = await p.medicamentParId(widget.medicamentId);
    final h = await p.horairesDe(widget.medicamentId);
    if (!mounted) return;
    setState(() {
      _m = m;
      _horaires = h;
      _chargement = false;
    });
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _rechargerStockDialog(Medicament m) async {
    final ctrl = TextEditingController(text: '10');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Recharger ${m.nom}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Quantité à ajouter',
            suffixText: 'unités',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Confirmer')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final q = int.tryParse(ctrl.text.trim()) ?? 0;
      if (q > 0) {
        await context.read<MedicamentProvider>().rechargerStock(m.id!, q);
        await _charger();
      }
    }
  }

  Future<void> _supprimer() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Supprimer ce médicament ?'),
        content: const Text(
          'Les horaires et rappels programmés seront supprimés. Votre historique des prises passées sera conservé (R8).',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Annuler')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(100, 44),
            ),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context
          .read<MedicamentProvider>()
          .supprimerMedicament(widget.medicamentId);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final m = _m;
    if (m == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Médicament introuvable')),
      );
    }

    final p = context.watch<MedicamentProvider>();
    final medColor = Color(m.colorValue);
    final aPhoto =
        !kIsWeb && m.photoPath != null && File(m.photoPath!).existsSync();
    final estJours = p.estimerJoursStockRestants(m);

    return Scaffold(
      appBar: AppBar(
        title: Text(m.nom),
        actions: [
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddEditScreen(medicament: m)),
              );
              _charger();
            },
          ),
          IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _supprimer,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // En-tête fiche
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  medColor.withValues(alpha: 0.16),
                  medColor.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: medColor.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                aPhoto
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          File(m.photoPath!),
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      )
                    : CircleAvatar(
                        radius: 36,
                        backgroundColor: medColor.withValues(alpha: 0.2),
                        child: Icon(MedFormHelper.iconFor(m.forme),
                            size: 36, color: medColor),
                      ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.nom,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${m.dosage.isNotEmpty ? '${m.dosage} • ' : ''}${m.forme}',
                        style: TextStyle(
                          fontSize: 15,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                      if (m.isExpired) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            '⛔ Médicament expiré',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Carte Stock & F20
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Stock disponible',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: medColor,
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: () => _rechargerStockDialog(m),
                        icon: const Icon(Icons.add_rounded, size: 17),
                        label: const Text('Recharger',
                            style: TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    m.isStockEmpty
                        ? '🚨 Stock épuisé (0 restant)'
                        : '${m.stock} ${m.forme.toLowerCase()}(s) en réserve',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: m.isStockAlert ? AppColors.danger : medColor,
                    ),
                  ),
                  if (estJours != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      estJours == 0
                          ? 'Stock insuffisant pour aujourd\'hui'
                          : 'Estimation F20 : suffisant pour environ $estJours jour(s)',
                      style: TextStyle(
                          fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (m.stock / (m.stock > 30 ? m.stock : 30))
                          .clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        m.isStockAlert ? AppColors.danger : medColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Horaires
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Horaires programmés',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  if (_horaires.isEmpty)
                    const Text('Aucun horaire configuré.',
                        style: TextStyle(color: Colors.grey))
                  else
                    for (final h in _horaires)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: medColor.withValues(alpha: 0.12),
                              child: Icon(Icons.access_time_rounded,
                                  size: 18, color: medColor),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${h.heureFormatee} • ${h.quantiteParPrise} ${m.forme.toLowerCase()}(s)',
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700),
                                  ),
                                  Text(h.joursFormates,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  const Divider(height: 22),
                  Row(
                    children: [
                      Text('Début : ${_fmtDate(m.dateDebut)}',
                          style: const TextStyle(fontSize: 13)),
                      const Spacer(),
                      Text(
                        m.dateFin != null
                            ? 'Fin : ${_fmtDate(m.dateFin!)}'
                            : 'Traitement continu',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                  if (m.dateExpiration != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Date d\'expiration : ${_fmtDate(m.dateExpiration!)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: m.isExpired ? AppColors.danger : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          if (m.remarque.isNotEmpty) ...[
            const SizedBox(height: 14),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Remarque',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(m.remarque, style: const TextStyle(height: 1.4)),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
