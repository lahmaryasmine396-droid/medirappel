import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as pth;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/horaire.dart';
import '../models/medicament.dart';
import '../providers/medicament_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/med_helpers.dart';

class AddEditScreen extends StatefulWidget {
  final Medicament? medicament;
  const AddEditScreen({super.key, this.medicament});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  static const _joursLabels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _dosage;
  late final TextEditingController _remarque;
  late final TextEditingController _stock;
  late final TextEditingController _seuil;

  String _forme = 'Comprimé';
  int _colorValue = 0xFF0B7A5C;
  DateTime _debut = DateTime.now();
  DateTime? _fin;
  DateTime? _expiration;
  String? _photo;
  List<Horaire> _horaires = [];
  bool _enregistrement = false;

  bool get _modif => widget.medicament != null;

  bool get _estExpire {
    if (_expiration == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp =
        DateTime(_expiration!.year, _expiration!.month, _expiration!.day);
    return !exp.isAfter(today);
  }

  @override
  void initState() {
    super.initState();
    final m = widget.medicament;
    _nom = TextEditingController(text: m?.nom ?? '');
    _dosage = TextEditingController(text: m?.dosage ?? '');
    _remarque = TextEditingController(text: m?.remarque ?? '');
    _stock = TextEditingController(text: (m?.stock ?? 20).toString());
    _seuil = TextEditingController(text: (m?.seuilAlerte ?? 5).toString());

    if (m != null) {
      _forme = m.forme;
      _colorValue = m.colorValue;
      _debut = m.dateDebut;
      _fin = m.dateFin;
      _expiration = m.dateExpiration;
      _photo = m.photoPath;
      _chargerHoraires(m.id!);
    }
  }

  @override
  void dispose() {
    _nom.dispose();
    _dosage.dispose();
    _remarque.dispose();
    _stock.dispose();
    _seuil.dispose();
    super.dispose();
  }

  Future<void> _chargerHoraires(int id) async {
    final h = await context.read<MedicamentProvider>().horairesDe(id);
    if (!mounted) return;
    setState(() => _horaires = h);
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _choisirPhoto(ImageSource source) async {
    try {
      final picked = await ImagePicker()
          .pickImage(source: source, maxWidth: 1024, imageQuality: 80);
      if (picked == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final dest = pth.join(
          dir.path, 'med_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await File(picked.path).copy(dest);
      if (!mounted) return;
      setState(() => _photo = dest);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible d'accéder à la photo")),
      );
    }
  }

  void _ajouterOuModifierHoraire({int? index}) async {
    final existant = index != null ? _horaires[index] : null;
    final heure = await showTimePicker(
      context: context,
      initialTime: existant != null
          ? TimeOfDay(hour: existant.heure, minute: existant.minute)
          : const TimeOfDay(hour: 8, minute: 0),
    );
    if (heure == null || !mounted) return;

    var jours = List<int>.from(existant?.joursSemaine ?? [1, 2, 3, 4, 5, 6, 7]);
    var qte = existant?.quantiteParPrise ?? 1;

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setStateDialog) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
              'Prise à ${heure.hour.toString().padLeft(2, '0')}:${heure.minute.toString().padLeft(2, '0')}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quantité par prise :',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed: qte > 1
                        ? () => setStateDialog(() => qte--)
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '$qte',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => setStateDialog(() => qte++),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Jours actifs :',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(7, (i) {
                  final j = i + 1;
                  final sel = jours.contains(j);
                  return FilterChip(
                    label: Text(_joursLabels[i]),
                    selected: sel,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    onSelected: (v) {
                      setStateDialog(() {
                        if (v) {
                          jours.add(j);
                        } else if (jours.length > 1) {
                          jours.remove(j);
                        }
                      });
                    },
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Annuler')),
            FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Valider')),
          ],
        ),
      ),
    );

    if (ok == true) {
      jours.sort();
      final nouveau = Horaire(
        medicamentId: widget.medicament?.id ?? 0,
        heure: heure.hour,
        minute: heure.minute,
        joursSemaine: jours,
        quantiteParPrise: qte,
      );
      setState(() {
        if (index != null) {
          _horaires[index] = nouveau;
        } else {
          _horaires.add(nouveau);
        }
      });
    }
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_estExpire && _horaires.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Impossible de programmer des prises avec un médicament expiré (R11).'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _enregistrement = true);

    final m = Medicament(
      id: widget.medicament?.id,
      nom: _nom.text.trim(),
      dosage: _dosage.text.trim(),
      forme: _forme,
      remarque: _remarque.text.trim(),
      stock: int.tryParse(_stock.text.trim()) ?? 0,
      seuilAlerte: int.tryParse(_seuil.text.trim()) ?? 5,
      dateExpiration: _expiration,
      photoPath: _photo,
      dateDebut: _debut,
      dateFin: _fin,
      colorValue: _colorValue,
    );

    final p = context.read<MedicamentProvider>();
    if (_modif) {
      await p.modifierMedicament(m, _horaires);
    } else {
      await p.ajouterMedicament(m, _horaires);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  Widget _sectionTitre(String titre, IconData icone) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      child: Row(
        children: [
          Icon(icone, size: 19, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            titre,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aPhoto = !kIsWeb && _photo != null && File(_photo!).existsSync();
    final medColor = Color(_colorValue);

    return Scaffold(
      appBar: AppBar(
        title: Text(_modif ? 'Modifier médicament' : 'Nouveau médicament'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Photo + Couleur
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: medColor.withValues(alpha: 0.14),
                    backgroundImage: aPhoto ? FileImage(File(_photo!)) : null,
                    child: !aPhoto
                        ? Icon(MedFormHelper.iconFor(_forme),
                            size: 46, color: medColor)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: () => showModalBottomSheet(
                        context: context,
                        builder: (c) => SafeArea(
                          child: Wrap(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.camera_alt_rounded),
                                title: const Text('Prendre une photo'),
                                onTap: () {
                                  Navigator.pop(c);
                                  _choisirPhoto(ImageSource.camera);
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.photo_library_rounded),
                                title: const Text('Choisir depuis la galerie'),
                                onTap: () {
                                  Navigator.pop(c);
                                  _choisirPhoto(ImageSource.gallery);
                                },
                              ),
                              if (_photo != null)
                                ListTile(
                                  leading: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  title: const Text('Supprimer la photo',
                                      style: TextStyle(color: Colors.red)),
                                  onTap: () {
                                    Navigator.pop(c);
                                    setState(() => _photo = null);
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Couleurs
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: MedFormHelper.palette.map((c) {
                final val = c.toARGB32();
                final sel = _colorValue == val;
                return GestureDetector(
                  onTap: () => setState(() => _colorValue = val),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: sel ? Colors.black87 : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: sel
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            _sectionTitre('Informations générales', Icons.info_outline_rounded),
            TextFormField(
              controller: _nom,
              decoration: const InputDecoration(
                labelText: 'Nom du médicament *',
                hintText: 'Ex: Paracétamol, Amoxicilline...',
                prefixIcon: Icon(Icons.medication_rounded),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Veuillez saisir le nom'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dosage,
              decoration: const InputDecoration(
                labelText: 'Dosage',
                hintText: 'Ex: 500 mg, 1000 mg...',
                prefixIcon: Icon(Icons.scale_rounded),
              ),
            ),
            const SizedBox(height: 16),

            _sectionTitre('Forme', Icons.category_rounded),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MedFormHelper.formes.map((f) {
                final sel = _forme == f;
                return ChoiceChip(
                  avatar: Icon(
                    MedFormHelper.iconFor(f),
                    size: 16,
                    color: sel ? Colors.white : Colors.grey.shade700,
                  ),
                  label: Text(f),
                  selected: sel,
                  selectedColor: medColor,
                  labelStyle: TextStyle(
                    color: sel ? Colors.white : null,
                    fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                  ),
                  onSelected: (v) {
                    if (v) setState(() => _forme = f);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            _sectionTitre('Stock & Expiration', Icons.inventory_2_rounded),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantité en stock',
                      prefixIcon: Icon(Icons.numbers_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _seuil,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Seuil alerte (déf. 5)',
                      prefixIcon: Icon(Icons.warning_amber_rounded),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate:
                      _expiration ?? DateTime.now().add(const Duration(days: 90)),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2040),
                );
                if (d != null) setState(() => _expiration = d);
              },
              icon: const Icon(Icons.event_available_rounded),
              label: Text(
                _expiration == null
                    ? 'Date d\'expiration (optionnelle)'
                    : 'Expire le : ${_fmtDate(_expiration!)}',
              ),
            ),
            if (_estExpire)
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.35)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: AppColors.danger),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Ce médicament est expiré. Aucune nouvelle prise ne peut être programmée (R11).',
                        style: TextStyle(
                          color: AppColors.danger,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),

            // Horaires
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionTitre('Horaires de prise', Icons.alarm_add_rounded),
                TextButton.icon(
                  onPressed: _estExpire ? null : () => _ajouterOuModifierHoraire(),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: const Text('Ajouter'),
                ),
              ],
            ),
            if (_horaires.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Aucun horaire programmé. Appuyez sur "Ajouter".',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              for (var i = 0; i < _horaires.length; i++)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: medColor.withValues(alpha: 0.14),
                      child: Icon(Icons.access_time_rounded, color: medColor),
                    ),
                    title: Text(
                      '${_horaires[i].heureFormatee}  •  ${_horaires[i].quantiteParPrise} ${_forme.toLowerCase()}(s)',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(_horaires[i].joursFormates),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _ajouterOuModifierHoraire(index: i),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red),
                          onPressed: () =>
                              setState(() => _horaires.removeAt(i)),
                        ),
                      ],
                    ),
                  ),
                ),
            const SizedBox(height: 20),

            _sectionTitre('Période de traitement', Icons.date_range_rounded),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _debut,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (d != null) setState(() => _debut = d);
                    },
                    icon: const Icon(Icons.today_rounded, size: 18),
                    label: Text('Début : ${_fmtDate(_debut)}',
                        style: const TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: _fin ?? _debut.add(const Duration(days: 7)),
                        firstDate: _debut,
                        lastDate: DateTime(2035),
                      );
                      if (d != null) setState(() => _fin = d);
                    },
                    icon: const Icon(Icons.event_rounded, size: 18),
                    label: Text(
                      _fin == null
                          ? 'Fin : Continue'
                          : 'Fin : ${_fmtDate(_fin!)}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
            if (_fin != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _fin = null),
                  child: const Text('Traitement continu (sans fin)'),
                ),
              ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _remarque,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Remarque (optionnelle)',
                hintText: 'Ex: Pendant le repas, avec un grand verre d\'eau...',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _enregistrement ? null : _enregistrer,
              icon: const Icon(Icons.check_circle_rounded),
              label: Text(_modif
                  ? 'Enregistrer les modifications'
                  : 'Ajouter le médicament'),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
