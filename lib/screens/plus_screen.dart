import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/prise.dart';
import '../providers/medicament_provider.dart';
import '../services/export_service.dart';
import '../theme/app_theme.dart';
import 'parametres_screen.dart';
import 'statistiques_screen.dart';

class PlusScreen extends StatelessWidget {
  const PlusScreen({super.key});

  Widget _tuile(
    BuildContext context, {
    required IconData icone,
    required Color couleur,
    required String titre,
    required String sousTitre,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: couleur.withValues(alpha: 0.14),
          child: Icon(icone, color: couleur),
        ),
        title: Text(titre,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        subtitle: Text(sousTitre, style: const TextStyle(fontSize: 13)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.read<MedicamentProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Plus')),
      body: ListView(
        padding: const EdgeInsets.only(top: 14, bottom: 24),
        children: [
          _tuile(
            context,
            icone: Icons.bar_chart_rounded,
            couleur: AppColors.primary,
            titre: 'Statistiques',
            sousTitre: 'Taux de respect et graphiques d\'observance',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatistiquesScreen()),
            ),
          ),
          _tuile(
            context,
            icone: Icons.picture_as_pdf_rounded,
            couleur: AppColors.danger,
            titre: 'Exporter l\'historique en PDF',
            sousTitre: 'Générer un rapport imprimable de vos prises',
            onTap: () async {
              final h = await p.historique();
              final prises =
                  h.where((x) => x.statut != StatutPrise.aVenir).toList();
              await ExportService.instance.exporterHistoriquePdf(
                prises: prises,
                getNomMed: (prise) =>
                    p.medicamentSync(prise.medicamentId)?.nom ??
                    prise.medicamentNom ??
                    'Médicament',
              );
            },
          ),
          _tuile(
            context,
            icone: Icons.settings_rounded,
            couleur: AppColors.info,
            titre: 'Paramètres',
            sousTitre: 'Notifications, mode sombre, code PIN, sauvegarde',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ParametresScreen()),
            ),
          ),
          _tuile(
            context,
            icone: Icons.info_outline_rounded,
            couleur: Colors.teal,
            titre: 'À propos',
            sousTitre: 'MediRappel • Version 1.0.0',
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'MediRappel',
              applicationVersion: '1.0.0 (2026 / 2027)',
              applicationIcon: CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.medication_rounded,
                    color: Colors.white, size: 28),
              ),
              children: const [
                SizedBox(height: 10),
                Text(
                  "Application mobile de rappel et de gestion des médicaments développée avec Flutter.",
                ),
                Divider(height: 20),
                Text("Réalisé par : Yasmine Lahmar",
                    style: TextStyle(fontWeight: FontWeight.w700)),
                Text("Encadrant : Sabrin Brahmi"),
                Text("Faculté des Sciences et Techniques de Sidi Bouzid"),
                SizedBox(height: 12),
                Text(
                  "Remarque : MediRappel est un outil d'organisation et de rappel. "
                  "Il ne fournit pas de diagnostic médical et ne remplace "
                  "pas l'avis d'un médecin ou d'un pharmacien.",
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
