import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/medicament_provider.dart';
import '../theme/app_theme.dart';

class StatistiquesScreen extends StatefulWidget {
  const StatistiquesScreen({super.key});

  @override
  State<StatistiquesScreen> createState() => _StatistiquesScreenState();
}

class _StatistiquesScreenState extends State<StatistiquesScreen> {
  int _jours = 7;
  int _prises = 0;
  int _manquees = 0;
  int _reportees = 0;
  int _ignorees = 0;
  int _taux = 100;
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final s = await context
        .read<MedicamentProvider>()
        .statistiquesPeriode(jours: _jours);
    if (!mounted) return;
    setState(() {
      _prises = s['prises'] ?? 0;
      _manquees = s['manquees'] ?? 0;
      _reportees = s['reportees'] ?? 0;
      _ignorees = s['ignorees'] ?? 0;
      _taux = s['taux'] ?? 100;
      _chargement = false;
    });
  }

  Widget _carteChiffre(
      IconData icone, Color couleur, String label, int valeur) {
    return Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: couleur.withValues(alpha: 0.14),
                child: Icon(icone, color: couleur, size: 22),
              ),
              const SizedBox(height: 8),
              Text('$valeur',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: couleur)),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _prises + _manquees + _reportees + _ignorees;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 32),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('7 derniers jours'),
                      selected: _jours == 7,
                      onSelected: (v) {
                        if (v) {
                          setState(() => _jours = 7);
                          _charger();
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('30 derniers jours'),
                      selected: _jours == 30,
                      onSelected: (v) {
                        if (v) {
                          setState(() => _jours = 30);
                          _charger();
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          _jours == 7
                              ? 'Observance cette semaine'
                              : 'Observance ce mois',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: 155,
                          height: 155,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 155,
                                height: 155,
                                child: CircularProgressIndicator(
                                  value: total == 0 ? 1.0 : _taux / 100,
                                  strokeWidth: 14,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor:
                                      AppColors.primary.withValues(alpha: 0.14),
                                  color: AppColors.primary,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$_taux %',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const Text('Taux de respect',
                                      style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  child: Row(
                    children: [
                      _carteChiffre(Icons.check_circle_rounded,
                          AppColors.success, 'Prises', _prises),
                      _carteChiffre(Icons.cancel_rounded, AppColors.danger,
                          'Manquées', _manquees),
                      _carteChiffre(Icons.snooze_rounded, AppColors.warning,
                          'Reportées', _reportees),
                      _carteChiffre(Icons.do_not_disturb_on_rounded,
                          Colors.blueGrey, 'Ignorées', _ignorees),
                    ],
                  ),
                ),
                if (total > 0)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Répartition des prises',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 185,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 38,
                                sections: [
                                  if (_prises > 0)
                                    PieChartSectionData(
                                      value: _prises.toDouble(),
                                      color: AppColors.success,
                                      title: '$_prises',
                                      radius: 48,
                                      titleStyle: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  if (_manquees > 0)
                                    PieChartSectionData(
                                      value: _manquees.toDouble(),
                                      color: AppColors.danger,
                                      title: '$_manquees',
                                      radius: 48,
                                      titleStyle: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  if (_reportees > 0)
                                    PieChartSectionData(
                                      value: _reportees.toDouble(),
                                      color: AppColors.warning,
                                      title: '$_reportees',
                                      radius: 48,
                                      titleStyle: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  if (_ignorees > 0)
                                    PieChartSectionData(
                                      value: _ignorees.toDouble(),
                                      color: Colors.blueGrey,
                                      title: '$_ignorees',
                                      radius: 48,
                                      titleStyle: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold),
                                    ),
                                ],
                              ),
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
