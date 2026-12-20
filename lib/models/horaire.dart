class Horaire {
  final int? id;
  final int medicamentId;
  final int heure;
  final int minute;
  final List<int> joursSemaine; // 1 = Lundi ... 7 = Dimanche
  final bool actif;
  final int quantiteParPrise;

  Horaire({
    this.id,
    required this.medicamentId,
    required this.heure,
    required this.minute,
    this.joursSemaine = const [1, 2, 3, 4, 5, 6, 7],
    this.actif = true,
    this.quantiteParPrise = 1,
  });

  String get heureFormatee {
    final h = heure.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get joursFormates {
    if (joursSemaine.length == 7 || joursSemaine.isEmpty) {
      return 'Tous les jours';
    }
    const noms = {
      1: 'Lun',
      2: 'Mar',
      3: 'Mer',
      4: 'Jeu',
      5: 'Ven',
      6: 'Sam',
      7: 'Dim',
    };
    final sorted = joursSemaine.toList()..sort();
    return sorted.map((d) => noms[d] ?? '').join(', ');
  }

  Horaire copyWith({
    int? id,
    int? medicamentId,
    int? heure,
    int? minute,
    List<int>? joursSemaine,
    bool? actif,
    int? quantiteParPrise,
  }) {
    return Horaire(
      id: id ?? this.id,
      medicamentId: medicamentId ?? this.medicamentId,
      heure: heure ?? this.heure,
      minute: minute ?? this.minute,
      joursSemaine: joursSemaine ?? this.joursSemaine,
      actif: actif ?? this.actif,
      quantiteParPrise: quantiteParPrise ?? this.quantiteParPrise,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicament_id': medicamentId,
      'heure': heure,
      'minute': minute,
      'jours_semaine': joursSemaine.join(','),
      'actif': actif ? 1 : 0,
      'quantite_par_prise': quantiteParPrise,
    };
  }

  factory Horaire.fromMap(Map<String, dynamic> map) {
    return Horaire(
      id: map['id'] as int?,
      medicamentId: map['medicament_id'] as int,
      heure: map['heure'] as int,
      minute: map['minute'] as int,
      joursSemaine: (map['jours_semaine'] as String)
          .split(',')
          .where((e) => e.isNotEmpty)
          .map(int.parse)
          .toList(),
      actif: (map['actif'] as int) == 1,
      quantiteParPrise: (map['quantite_par_prise'] as int?) ?? 1,
    );
  }
}
