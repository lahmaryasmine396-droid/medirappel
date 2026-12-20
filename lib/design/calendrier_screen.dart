import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class CalendrierScreen extends StatefulWidget {
  const CalendrierScreen({super.key});

  @override
  State<CalendrierScreen> createState() => _CalendrierScreenState();
}

class _CalendrierScreenState extends State<CalendrierScreen> {
  int _sel = 29;
  static const _jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

  @override
  Widget build(BuildContext context) {
    // 1 octobre 2026 = jeudi => 3 cases vides (semaine commence lundi)
    const offset = 3;
    final cells = <Widget>[
      for (final j in _jours)
        Center(child: Text(j, style: const TextStyle(fontSize: 11, color: Colors.grey))),
      for (var i = 0; i < offset; i++) const SizedBox(),
      for (var d = 1; d <= 31; d++)
        GestureDetector(
          onTap: () => setState(() => _sel = d),
          child: Container(
            margin: const EdgeInsets.all(3),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _sel == d ? AppColors.vertFonce : null,
            ),
            child: Text('$d',
                style: TextStyle(fontSize: 13, color: _sel == d ? Colors.white : null)),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Calendrier')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.chevron_left),
                      Text('Octobre 2026', style: TextStyle(fontWeight: FontWeight.w600)),
                      Icon(Icons.chevron_right),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 7,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: cells,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Prises du $_sel octobre',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          for (final p in demoPrises) PriseTile(p),
        ],
      ),
    );
  }
}
