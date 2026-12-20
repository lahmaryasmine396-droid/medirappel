import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/medicament_provider.dart';
import '../widgets/med_helpers.dart';
import 'calendrier_screen.dart';
import 'historique_screen.dart';
import 'home_screen.dart';
import 'medicaments_screen.dart';
import 'plus_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _aller(int i) {
    if (i == 0) {
      context.read<MedicamentProvider>().chargerPrisesDuJour(DateTime.now());
    }
    setState(() => _index = i);
  }

  Widget _page() {
    switch (_index) {
      case 0:
        return HomeScreen(onVoirTout: () => _aller(1));
      case 1:
        return const MedicamentsScreen();
      case 2:
        return const CalendrierScreen();
      case 3:
        return const HistoriqueScreen();
      default:
        return const PlusScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<MedicamentProvider>().langue;

    return Scaffold(
      body: _page(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _aller,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: AppStrings.t(lang, 'Accueil', 'الرئيسية'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.medication_outlined),
            selectedIcon: const Icon(Icons.medication_rounded),
            label: AppStrings.t(lang, 'Médicaments', 'الأدوية'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month_rounded),
            label: AppStrings.t(lang, 'Calendrier', 'التقويم'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history_rounded),
            label: AppStrings.t(lang, 'Historique', 'السجل'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: AppStrings.t(lang, 'Plus', 'المزيد'),
          ),
        ],
      ),
    );
  }
}
