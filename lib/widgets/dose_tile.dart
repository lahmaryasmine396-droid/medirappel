import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/medicament.dart';
import '../models/prise.dart';
import '../providers/medicament_provider.dart';
import '../theme/app_theme.dart';
import 'med_helpers.dart';

class DoseTile extends StatelessWidget {
  final Prise prise;
  final Medicament? medicament;
  final bool showQuickActions;
  final VoidCallback? onTap;

  const DoseTile({
    super.key,
    required this.prise,
    this.medicament,
    this.showQuickActions = true,
    this.onTap,
  });

  String _fmtHeure(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = context.read<MedicamentProvider>();
    final med = medicament ?? p.medicamentSync(prise.medicamentId);
    final medColor =
        med != null ? Color(med.colorValue) : AppColors.primary;
    final nom = med?.nom ?? prise.medicamentNom ?? 'Médicament';
    final dosage = med?.dosage ?? '';
    final forme = med?.forme ?? 'Comprimé';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: medColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          MedFormHelper.iconFor(forme),
                          color: medColor,
                          size: 22,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _fmtHeure(prise.datePrevue),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: medColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nom,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${dosage.isNotEmpty ? '$dosage • ' : ''}${prise.quantitePrise} ${forme.toLowerCase()}(s)',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    statut: prise.statut,
                    nbReports: prise.nbReports,
                  ),
                ],
              ),
              if (showQuickActions && prise.isPending) ...[
                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          p.marquerPris(prise);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Prise confirmée pour $nom (-${prise.quantitePrise}).'),
                              backgroundColor: AppColors.success,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Pris', style: TextStyle(fontSize: 13)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.warning,
                          side: BorderSide(
                            color: prise.canSnooze
                                ? AppColors.warning
                                : Colors.grey.shade400,
                          ),
                          minimumSize: const Size(0, 42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: prise.canSnooze
                            ? () async {
                                await p.reporter(prise);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Reporté de ${p.dureeReportMinutes} min (${prise.nbReports + 1}/3).',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            : null,
                        icon: const Icon(Icons.snooze_rounded, size: 17),
                        label: Text(
                          prise.canSnooze
                              ? '+${p.dureeReportMinutes}m'
                              : 'Max 3',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Ignorer',
                      onPressed: () {
                        p.ignorerPrise(prise);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Prise marquée comme ignorée.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.close_rounded,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
