import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/medicament_provider.dart';
import 'screens/main_shell.dart';
import 'screens/pin_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final provider = MedicamentProvider();
  try {
    await provider.init();
  } catch (e) {
    debugPrint('Init warning: $e');
  }

  final prefs = await SharedPreferences.getInstance();
  final splashVu = prefs.getBool('splash_vu') ?? false;

  runApp(
    ChangeNotifierProvider<MedicamentProvider>.value(
      value: provider,
      child: MediRappelApp(splashVu: splashVu),
    ),
  );
}

class MediRappelApp extends StatefulWidget {
  final bool splashVu;
  const MediRappelApp({super.key, required this.splashVu});

  @override
  State<MediRappelApp> createState() => _MediRappelAppState();
}

class _MediRappelAppState extends State<MediRappelApp> {
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MedicamentProvider>();
    final needsPin = p.pinCode != null && p.pinCode!.isNotEmpty && !_unlocked;

    return MaterialApp(
      title: 'MediRappel',
      debugShowCheckedModeBanner: false,
      themeMode: p.modeSombre ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return Directionality(
          textDirection:
              p.langue == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(p.tailleTexte),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: needsPin
          ? PinScreen(
              expectedPin: p.pinCode,
              onSuccess: () => setState(() => _unlocked = true),
            )
          : (widget.splashVu ? const MainShell() : const SplashScreen()),
    );
  }
}
