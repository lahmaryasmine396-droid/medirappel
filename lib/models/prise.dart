enum StatutPrise { pris, manque, reporte, ignore, aVenir }

class Prise {
  final int? id;
  final int medicamentId;
  final int? horaireId;
  final DateTime datePrevue;
  final DateTime? dateReelle;
  final StatutPrise statut;
  final int nbReports;
  final int quantitePrise;
  final String? medicamentNom;

  Prise({
    this.id,
    required this.medicamentId,
    this.horaireId,
    required this.datePrevue,
    this.dateReelle,
    this.statut = StatutPrise.aVenir,
    this.nbReports = 0,
    this.quantitePrise = 1,
    this.medicamentNom,
  });

  bool get canSnooze => nbReports < 3; // Règle R2 : max 3 reports
  bool get isPending =>
      statut == StatutPrise.aVenir || statut == StatutPrise.reporte;

  Prise copyWith({
    int? id,
    DateTime? dateReelle,
    StatutPrise? statut,
    DateTime? datePrevue,
    int? nbReports,
    int? quantitePrise,
    String? medicamentNom,
  }) {
    return Prise(
      id: id ?? this.id,
      medicamentId: medicamentId,
      horaireId: horaireId,
      datePrevue: datePrevue ?? this.datePrevue,
      dateReelle: dateReelle ?? this.dateReelle,
      statut: statut ?? this.statut,
      nbReports: nbReports ?? this.nbReports,
      quantitePrise: quantitePrise ?? this.quantitePrise,
      medicamentNom: medicamentNom ?? this.medicamentNom,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicament_id': medicamentId,
      'horaire_id': horaireId,
      'date_prevue': datePrevue.toIso8601String(),
      'date_reelle': dateReelle?.toIso8601String(),
      'statut': statut.name,
      'nb_reports': nbReports,
      'quantite_prise': quantitePrise,
      'medicament_nom': medicamentNom,
    };
  }

  factory Prise.fromMap(Map<String, dynamic> map) {
    return Prise(
      id: map['id'] as int?,
      medicamentId: map['medicament_id'] as int,
      horaireId: map['horaire_id'] as int?,
      datePrevue: DateTime.parse(map['date_prevue'] as String),
      dateReelle: map['date_reelle'] != null
          ? DateTime.parse(map['date_reelle'] as String)
          : null,
      statut: StatutPrise.values.firstWhere(
        (s) => s.name == map['statut'],
        orElse: () => StatutPrise.aVenir,
      ),
      nbReports: (map['nb_reports'] as int?) ?? 0,
      quantitePrise: (map['quantite_prise'] as int?) ?? 1,
      medicamentNom: map['medicament_nom'] as String?,
    );
  }
}
