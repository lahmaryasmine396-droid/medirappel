import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/medicament_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/dose_tile.dart';
import 'detail_screen.dart';

class CalendrierScreen extends StatefulWidget {
  const CalendrierScreen({super.key});

  @override
  State<CalendrierScreen> createState() => _CalendrierScreenState();
}

class _CalendrierScreenState extends State<CalendrierScreen> {
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _charger(_date));
  }

  Future<void> _charger(DateTime d) async {
    final p = context.read<MedicamentProvider>();
    await p.genererPrisesDuJour(d);
    await p.chargerPrisesDuJour(d);
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MedicamentProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Calendrier')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: CalendarDatePicker(
              initialDate: _date,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
              onDateChanged: (d) {
                setState(() => _date = d);
                _charger(d);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Prises du ${_fmtDate(_date)}',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800),
                ),
                Text(
                  '${p.prisesDuJour.length} rappel(s)',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: p.prisesDuJour.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.event_available_rounded,
                            size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 10),
                        const Text('Aucune prise prévue ce jour',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 90),
                    itemCount: p.prisesDuJour.length,
                    itemBuilder: (context, i) {
                      final prise = p.prisesDuJour[i];
                      return DoseTile(
                        prise: prise,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DetailScreen(medicamentId: prise.medicamentId),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
