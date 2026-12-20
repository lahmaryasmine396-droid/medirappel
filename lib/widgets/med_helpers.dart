import 'package:flutter/material.dart';
import '../models/prise.dart';
import '../theme/app_theme.dart';

class MedFormHelper {
  static const List<String> formes = [
    'Comprimé',
    'Gélule',
    'Sirop',
    'Gouttes',
    'Sachet',
    'Injection',
    'Pommade',
    'Inhalateur',
    'Autre',
  ];

  static const List<Color> palette = [
    Color(0xFF0B7A5C), // Emeraude médical
    Color(0xFF0284C7), // Bleu clinique
    Color(0xFF7C3AED), // Violet
    Color(0xFFEA580C), // Orange vif
    Color(0xFFDC2626), // Rouge corail
    Color(0xFFDB2777), // Rose
    Color(0xFF0D9488), // Turquoise
    Color(0xFF4F46E5), // Indigo
  ];

  static IconData iconFor(String forme) {
    switch (forme.toLowerCase()) {
      case 'comprimé':
        return Icons.medication_rounded;
      case 'gélule':
        return Icons.album_rounded;
      case 'sirop':
        return Icons.local_drink_rounded;
      case 'gouttes':
      case 'goutte':
        return Icons.water_drop_rounded;
      case 'sachet':
        return Icons.inventory_2_rounded;
      case 'injection':
        return Icons.vaccines_rounded;
      case 'pommade':
        return Icons.spa_rounded;
      case 'inhalateur':
        return Icons.air_rounded;
      default:
        return Icons.medical_services_rounded;
    }
  }
}

class StatusBadge extends StatelessWidget {
  final StatutPrise statut;
  final int nbReports;

  const StatusBadge({
    super.key,
    required this.statut,
    this.nbReports = 0,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    final String label;

    switch (statut) {
      case StatutPrise.pris:
        color = AppColors.success;
        icon = Icons.check_circle_rounded;
        label = 'Pris';
        break;
      case StatutPrise.reporte:
        color = AppColors.warning;
        icon = Icons.snooze_rounded;
        label = nbReports > 0 ? 'Reporté ($nbReports/3)' : 'Reporté';
        break;
      case StatutPrise.manque:
        color = AppColors.danger;
        icon = Icons.cancel_rounded;
        label = 'Manqué';
        break;
      case StatutPrise.ignore:
        color = Colors.blueGrey;
        icon = Icons.do_not_disturb_on_rounded;
        label = 'Ignoré';
        break;
      case StatutPrise.aVenir:
        color = AppColors.info;
        icon = Icons.schedule_rounded;
        label = 'À venir';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class AppStrings {
  static String t(String lang, String fr, String ar) =>
      lang == 'ar' ? ar : fr;
}
