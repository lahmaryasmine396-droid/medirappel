import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/medicament_provider.dart';
import '../services/export_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import 'pin_screen.dart';

class ParametresScreen extends StatelessWidget {
  const ParametresScreen({super.key});

  Widget _icone(IconData i, {Color color = AppColors.primary}) => CircleAvatar(
        radius: 20,
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(i, color: color, size: 20),
      );

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Colors.grey.shade600,
            letterSpacing: 0.3,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MedicamentProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _sectionLabel('NOTIFICATIONS & RAPPELS'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: _icone(Icons.notifications_active_rounded),
                  title: const Text('Notifications',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Activer / désactiver les rappels'),
                  value: p.notificationsActives,
                  onChanged: (v) => p.setNotificationsActives(v),
                ),
                const Divider(height: 1, indent: 68),
                SwitchListTile(
                  secondary: _icone(Icons.vibration_rounded,
                      color: AppColors.info),
                  title: const Text('Vibrations',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Vibrer lors des rappels'),
                  value: p.vibrationActive,
                  onChanged: (v) => p.setVibrationActive(v),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  leading:
                      _icone(Icons.snooze_rounded, color: AppColors.warning),
                  title: const Text('Durée du report',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${p.dureeReportMinutes} minutes (max 3x)'),
                  trailing: DropdownButton<int>(
                    value: p.dureeReportMinutes,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 5, child: Text('5 min')),
                      DropdownMenuItem(value: 10, child: Text('10 min')),
                      DropdownMenuItem(value: 15, child: Text('15 min')),
                      DropdownMenuItem(value: 30, child: Text('30 min')),
                    ],
                    onChanged: (v) {
                      if (v != null) p.setDureeReport(v);
                    },
                  ),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  leading: _icone(Icons.notification_add_rounded,
                      color: AppColors.success),
                  title: const Text('Tester les notifications',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Envoyer une alerte immédiate'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    NotificationService.instance.testerNotification();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notification test envoyée !'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          _sectionLabel('APPARENCE & ACCESSIBILITÉ'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary:
                      _icone(Icons.dark_mode_rounded, color: Colors.indigo),
                  title: const Text('Mode sombre',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  value: p.modeSombre,
                  onChanged: (v) => p.setModeSombre(v),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  leading:
                      _icone(Icons.text_fields_rounded, color: Colors.teal),
                  title: const Text('Taille du texte',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: DropdownButton<double>(
                    value: p.tailleTexte,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 1.0, child: Text('Normal')),
                      DropdownMenuItem(value: 1.15, child: Text('Grand')),
                      DropdownMenuItem(value: 1.3, child: Text('Très grand')),
                    ],
                    onChanged: (v) {
                      if (v != null) p.setTailleTexte(v);
                    },
                  ),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  leading:
                      _icone(Icons.language_rounded, color: Colors.deepPurple),
                  title: const Text('Langue',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: DropdownButton<String>(
                    value: p.langue,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'fr', child: Text('Français')),
                      DropdownMenuItem(value: 'ar', child: Text('العربية')),
                    ],
                    onChanged: (v) {
                      if (v != null) p.setLangue(v);
                    },
                  ),
                ),
              ],
            ),
          ),

          _sectionLabel('SÉCURITÉ & SAUVEGARDE (F21 / R13)'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary:
                      _icone(Icons.lock_rounded, color: AppColors.primaryDark),
                  title: const Text('Code PIN de sécurité',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    p.pinCode != null
                        ? 'Protection par PIN activée'
                        : 'Protéger l\'accès à l\'application',
                  ),
                  value: p.pinCode != null,
                  onChanged: (enable) async {
                    if (enable) {
                      final newPin = await Navigator.push<String>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PinScreen(isSetup: true),
                        ),
                      );
                      if (newPin != null) {
                        await p.setPinCode(newPin);
                      }
                    } else {
                      await p.setPinCode(null);
                    }
                  },
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  leading: _icone(Icons.save_alt_rounded, color: AppColors.info),
                  title: const Text('Sauvegarder les données',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Enregistrer une copie locale'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final path = await ExportService.instance
                        .sauvegarderDonneesLocales();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Sauvegarde enregistrée : $path'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  leading: _icone(Icons.restore_rounded, color: AppColors.warning),
                  title: const Text('Restaurer une sauvegarde',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Remplacer les données locales'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        title: const Text('Confirmer la restauration ?'),
                        content: const Text(
                          'Attention : cette action va remplacer toutes vos données actuelles par celles de la dernière sauvegarde locale (R13).',
                        ),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(c, false),
                              child: const Text('Annuler')),
                          FilledButton(
                              onPressed: () => Navigator.pop(c, true),
                              child: const Text('Restaurer')),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      try {
                        await ExportService.instance.restaurerDonneesLocales();
                        await p.rafraichirTout();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Données restaurées avec succès !'),
                            backgroundColor: AppColors.success,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$e'),
                            backgroundColor: AppColors.danger,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),

          // Conseil batterie Android (A4)
          Card(
            margin: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            color: AppColors.info.withValues(alpha: 0.08),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.battery_saver_rounded, color: AppColors.info),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Conseil Android (A4) : pour garantir la réception des rappels lorsque l\'application est fermée, désactivez l\'optimisation de batterie pour MediRappel dans les paramètres Android.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            color: AppColors.primary.withValues(alpha: 0.08),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: AppColors.primary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'MediRappel est un outil d\'organisation et de rappel. '
                      'Il ne fournit pas de diagnostic médical et ne remplace '
                      'pas l\'avis d\'un médecin ou d\'un pharmacien.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
