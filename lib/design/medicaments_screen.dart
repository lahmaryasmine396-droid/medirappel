import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'ajouter_screen.dart';
import 'detail_screen.dart';

class MedicamentsScreen extends StatefulWidget {
  const MedicamentsScreen({super.key});

  @override
  State<MedicamentsScreen> createState() => _MedicamentsScreenState();
}

class _MedicamentsScreenState extends State<MedicamentsScreen> {
  String _q = '';
  int _f = 0;
  static const _labels = ['Tous', 'En cours', 'Stock faible'];

  @override
  Widget build(BuildContext context) {
    final list = demoMeds.where((m) {
      final ok = m.nom.toLowerCase().contains(_q.toLowerCase());
      if (_f == 2) return ok && m.stock <= 5;
      return ok;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes médicaments')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.vertFonce,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const AjouterScreen())),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(
                hintText: 'Rechercher un médicament...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_labels[i]),
                      selected: _f == i,
                      showCheckmark: false,
                      selectedColor: AppColors.vertFonce,
                      labelStyle: TextStyle(color: _f == i ? Colors.white : null),
                      onSelected: (_) => setState(() => _f = i),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final m in list)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => DetailScreen(med: m))),
                      leading: CircleAvatar(
                        backgroundColor: m.couleur.withOpacity(0.2),
                        child: Icon(Icons.medication, color: m.couleur),
                      ),
                      title: Text(m.nom,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Text('${m.forme}  •  Stock : ${m.stock}',
                          style: const TextStyle(fontSize: 12)),
                      trailing: m.stock <= 5
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('Faible',
                                  style: TextStyle(color: Colors.orange, fontSize: 11)),
                            )
                          : const Icon(Icons.chevron_right),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
