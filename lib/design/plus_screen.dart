import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'stats_screen.dart';
import 'auth_service.dart';
import 'login_screen.dart';

class PlusScreen extends StatelessWidget {
  const PlusScreen({super.key});

  Widget _tile(IconData i, String t, {VoidCallback? onTap, Widget? trailing}) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          onTap: onTap,
          leading: Icon(i, color: AppColors.vertClair),
          title: Text(t, style: const TextStyle(fontSize: 14)),
          trailing: trailing ?? const Icon(Icons.chevron_right),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plus')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(Icons.bar_chart, 'Statistiques',
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const StatsScreen()))),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier,
            builder: (_, mode, __) => _tile(
              Icons.dark_mode_outlined,
              'Mode sombre',
              trailing: Switch(
                value: mode == ThemeMode.dark,
                activeColor: AppColors.vertClair,
                onChanged: (v) =>
                    themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light,
              ),
            ),
          ),
          _tile(Icons.notifications_none, 'Notifications'),
          _tile(Icons.wifi_off, 'Fonctionne hors ligne'),
          _tile(Icons.info_outline, 'À propos (MediRappel v1.0)'),
          _tile(Icons.logout, 'Se déconnecter', onTap: () async {
            await AuthService.logout();
            if (!context.mounted) return;
            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (r) => false);
          }),
        ],
      ),
    );
  }
}
