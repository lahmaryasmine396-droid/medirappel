import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'design/common.dart';
import 'design/splash_screen.dart';

void main() => runApp(const MediDesignApp());

class MediDesignApp extends StatelessWidget {
  const MediDesignApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'MediRappel',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: const SplashScreen(),
      ),
    );
  }
}
