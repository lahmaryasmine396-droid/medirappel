import 'package:flutter/material.dart';

class AjouterScreen extends StatefulWidget {
  const AjouterScreen({super.key});

  @override
  State<AjouterScreen> createState() => _AjouterScreenState();
}

class _AjouterScreenState extends State<AjouterScreen> {
  final _debut = TextEditingController();
  final _fin = TextEditingController();
  String _forme = 'Comprimé';

  Future<void> _pick(TextEditingController c) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      c.text =
          '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un médicament')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.camera_alt_outlined, size: 28),
                  SizedBox(height: 4),
                  Text('Ajouter une photo', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
          _label('Nom du médicament *'),
          const TextField(decoration: InputDecoration(hintText: 'Ex : Paracétamol')),
          _label('Dosage *'),
          const TextField(decoration: InputDecoration(hintText: 'Ex : 500 mg')),
          _label('Forme *'),
          DropdownButtonFormField<String>(
            value: _forme,
            items: const ['Comprimé', 'Gélule', 'Sirop', 'Injection']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => setState(() => _forme = v ?? 'Comprimé'),
          ),
          _label('Quantité disponible *'),
          const TextField(
              keyboardType: TextInputType.number,
              decoration: InputDecoration(hintText: 'Ex : 20')),
          _label('Date de début *'),
          TextField(
            controller: _debut,
            readOnly: true,
            onTap: () => _pick(_debut),
            decoration: const InputDecoration(
                hintText: 'jj/mm/aaaa', suffixIcon: Icon(Icons.calendar_today_outlined)),
          ),
          _label('Date de fin (optionnelle)'),
          TextField(
            controller: _fin,
            readOnly: true,
            onTap: () => _pick(_fin),
            decoration: const InputDecoration(
                hintText: 'jj/mm/aaaa', suffixIcon: Icon(Icons.calendar_today_outlined)),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Médicament enregistré')));
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
