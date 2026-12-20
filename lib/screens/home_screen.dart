import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/medicament.dart';
import '../models/prise.dart';
import '../providers/medicament_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dose_tile.dart';
import '../widgets/med_helpers.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onVoirTout;
  const HomeScreen({super.key, required this.onVoirTout});

  static const _mois = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];

  String _heure(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  void _showRefillDialog(
      BuildContext context, MedicamentProvider p, Medicament med) {
    final ctrl = TextEditingController(text: '10');
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Recharger : ${med.nom}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stock actuel : ${med.stock} ${med.forme.toLowerCase()}(s)'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Quantité à ajouter',
                suffixText: 'unités',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Annuler')),
          FilledButton(
            onPressed: () {
              final q = int.tryParse(ctrl.text.trim()) ?? 0;
              if (q > 0) {
                p.rechargerStock(med.id!, q);
                Navigator.pop(c);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('+$q unités ajoutées à ${med.nom}'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(BuildContext context,
      {required IconData icon,
      required Color color,
      required String value,
      required String label}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MedicamentProvider>();
    final now = DateTime.now();
    final prises = p.prisesAujourdHui;

    final faites = prises.where((x) => x.statut == StatutPrise.pris).length;
    final manquees =
        prises.where((x) => x.statut == StatutPrise.manque).length;
    final total = prises.length;

    final aVenir = prises.where((x) => x.isPending).toList()
      ..sort((a, b) => a.datePrevue.compareTo(b.datePrevue));
    final prochaine = aVenir.isEmpty ? null : aVenir.first;
    final medProchaine =
        prochaine == null ? null : p.medicamentSync(prochaine.medicamentId);

    final lowStock = p.medicaments.where((m) => m.isStockAlert).toList();
    final expAlerts = p.medicaments
        .where((m) => m.isExpired || m.isExpiringSoon)
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          AppStrings.t(p.langue, 'Ajouter', 'إضافة'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => p.rafraichirTout(),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ----- En-tête Dégradé Moderne -----
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.of(context).padding.top + 18, 20, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.t(
                                  p.langue, 'Bonjour 👋', 'مرحباً 👋'),
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${now.day} ${_mois[now.month - 1]} ${now.year}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              p.notificationsActives
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_off_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              p.notificationsActives ? 'Actifs' : 'Pause',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ----- F19 : Tableau de bord intelligent -----
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                children: [
                  _kpiCard(
                    context,
                    icon: Icons.medication_rounded,
                    color: AppColors.primary,
                    value: '${p.medicaments.length}',
                    label: AppStrings.t(p.langue, 'Médicaments', 'الأدوية'),
                  ),
                  const SizedBox(width: 10),
                  _kpiCard(
                    context,
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                    value: '$faites/$total',
                    label: AppStrings.t(p.langue, 'Pris aujourd\'hui', 'اليوم'),
                  ),
                  const SizedBox(width: 10),
                  _kpiCard(
                    context,
                    icon: Icons.warning_amber_rounded,
                    color:
                        manquees > 0 ? AppColors.danger : AppColors.info,
                    value: '$manquees',
                    label: AppStrings.t(p.langue, 'Oubliées', 'فائتة'),
                  ),
                ],
              ),
            ),

            // ----- F16 / R5 / R6 : Alertes Stock Faible ou Épuisé -----
            if (lowStock.isNotEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.inventory_2_rounded,
                            color: Color(0xFFC2410C), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Alerte stock (${lowStock.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: Color(0xFF9A3412),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final m in lowStock.take(3))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.isStockEmpty
                                    ? '🚨 ${m.nom} : Stock épuisé !'
                                    : '⚠️ ${m.nom} : il reste ${m.stock} unité(s)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF9A3412),
                                ),
                              ),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFFC2410C),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: () =>
                                  _showRefillDialog(context, p, m),
                              child: const Text('+ Recharger',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

            // ----- F17 / R11 : Alertes d'Expiration -----
            if (expAlerts.isNotEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 2),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.event_busy_rounded,
                            color: AppColors.danger, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Alerte date d\'expiration',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: Color(0xFF991B1B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final m in expAlerts.take(3))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          m.isExpired
                              ? '⛔ ${m.nom} est expiré (veuillez vérifier/remplacer).'
                              : '⏳ ${m.nom} expire dans ${m.daysUntilExpiration} jour(s).',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF991B1B),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

            // ----- Prochaine Prise (Hero Card) -----
            if (prochaine != null) ...[
              const SizedBox(height: 10),
              Builder(builder: (context) {
                final medColor = medProchaine != null
                    ? Color(medProchaine.colorValue)
                    : AppColors.primary;
                final nom = medProchaine?.nom ??
                    prochaine.medicamentNom ??
                    'Médicament';
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        medColor,
                        medColor.withValues(alpha: 0.82),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: medColor.withValues(alpha: 0.3),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.alarm_on_rounded,
                                    color: Colors.white, size: 15),
                                SizedBox(width: 6),
                                Text(
                                  'PROCHAINE PRISE',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _heure(prochaine.datePrevue),
                              style: TextStyle(
                                color: medColor,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              MedFormHelper.iconFor(
                                  medProchaine?.forme ?? 'Comprimé'),
                              color: Colors.white,
                              size: 28,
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
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${medProchaine?.dosage ?? ''} • ${prochaine.quantitePrise} ${medProchaine?.forme.toLowerCase() ?? 'unité'}(s)',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primaryDark,
                                minimumSize: const Size(0, 46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () {
                                p.marquerPris(prochaine);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('Prise confirmée pour $nom !'),
                                    backgroundColor: AppColors.success,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.check_circle_rounded,
                                  size: 19),
                              label: const Text('Pris'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                    color: Colors.white, width: 1.5),
                                minimumSize: const Size(0, 46),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: prochaine.canSnooze
                                  ? () => p.reporter(prochaine)
                                  : null,
                              icon: const Icon(Icons.snooze_rounded, size: 17),
                              label: Text('+${p.dureeReportMinutes}m'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ] else
              Card(
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor:
                            AppColors.success.withValues(alpha: 0.12),
                        child: const Icon(Icons.check_circle_rounded,
                            size: 28, color: AppColors.success),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Aucune prise en attente',
                                style: TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w700)),
                            Text('Vous êtes à jour pour le moment.',
                                style: TextStyle(
                                    fontSize: 13, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // ----- Progression & Prises du jour -----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.t(
                        p.langue, "Prises d'aujourd'hui", 'جرعات اليوم'),
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '$faites / $total pris',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            if (total > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: faites / total,
                    minHeight: 8,
                    color: AppColors.primary,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                  ),
                ),
              ),

            if (prises.isEmpty)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Text(
                    "Aucune prise prévue aujourd'hui. Appuyez sur + Ajouter pour programmer un médicament.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
              )
            else
              for (final prise in prises)
                DoseTile(
                  prise: prise,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DetailScreen(medicamentId: prise.medicamentId),
                    ),
                  ),
                ),

            // ----- Mes médicaments (aperçu rapide) -----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.t(p.langue, 'Mes médicaments', 'أدويتي'),
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  TextButton(
                    onPressed: onVoirTout,
                    child: const Text('Voir tout'),
                  ),
                ],
              ),
            ),
            if (p.medicaments.isNotEmpty)
              SizedBox(
                height: 136,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: p.medicaments.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final m = p.medicaments[i];
                    final col = Color(m.colorValue);
                    final estJours = p.estimerJoursStockRestants(m);
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailScreen(medicamentId: m.id!),
                        ),
                      ),
                      child: Container(
                        width: 170,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: m.isExpired || m.isStockEmpty
                                ? AppColors.danger.withValues(alpha: 0.45)
                                : Theme.of(context)
                                    .dividerColor
                                    .withValues(alpha: 0.14),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: col.withValues(alpha: 0.14),
                                  child: Icon(MedFormHelper.iconFor(m.forme),
                                      size: 20, color: col),
                                ),
                                if (m.isExpired)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.danger
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'Expiré',
                                      style: TextStyle(
                                        color: AppColors.danger,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              m.nom,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              m.isStockEmpty
                                  ? 'Stock épuisé'
                                  : 'Stock : ${m.stock}${estJours != null ? ' (~${estJours}j)' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: m.isStockAlert
                                    ? AppColors.danger
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
