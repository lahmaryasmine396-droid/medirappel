import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class _Entry {
  final String date;
  final Prise p;
  const _Entry(this.date, this.p);
}

const _data = [
  _Entry("Aujourd'hui", Prise('08:00', 'Paracétamol 500 mg', '', 'pris')),
  _Entry("Aujourd'hui", Prise('14:00', 'Amoxicilline 1 g', '', 'avenir')),
  _Entry("Aujourd'hui", Prise('20:00', 'Vitamine D 1000 UI', '', 'avenir')),
  _Entry('09 Octobre 2026', Prise('08:00', 'Paracétamol 500 mg', '', 'pris')),
  _Entry('09 Octobre 2026', Prise('14:00', 'Ibuprofène 400 mg', '', 'pris')),
  _Entry('08 Octobre 2026', Prise('20:00', 'Vitamine D 1000 UI', '', 'manque')),
];

class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  bool _parDate = false;

  @override
  Widget build(BuildContext context) {
    final sorted = [..._data];
    if (!_parDate) sorted.sort((a, b) => a.p.med.compareTo(b.p.med));

    final widgets = <Widget>[];
    String? last;
    for (final e in sorted) {
      final key = _parDate ? e.date : e.p.med;
      if (key != last) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 8),
          child: Text(key, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ));
        last = key;
      }
      widgets.add(PriseTile(e.p));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              ChoiceChip(
                label: const Text('Par médicament'),
                selected: !_parDate,
                showCheckmark: false,
                selectedColor: AppColors.vertFonce,
                labelStyle: TextStyle(color: !_parDate ? Colors.white : null),
                onSelected: (_) => setState(() => _parDate = false),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Par date'),
                selected: _parDate,
                showCheckmark: false,
                selectedColor: AppColors.vertFonce,
                labelStyle: TextStyle(color: _parDate ? Colors.white : null),
                onSelected: (_) => setState(() => _parDate = true),
              ),
            ],
          ),
          ...widgets,
        ],
      ),
    );
  }
}
