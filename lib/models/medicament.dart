class Medicament {
  final int? id;
  final String nom;
  final String dosage;
  final String forme;
  final String remarque;
  final int stock;
  final int seuilAlerte;
  final DateTime? dateExpiration;
  final String? photoPath;
  final DateTime dateDebut;
  final DateTime? dateFin;
  final int colorValue;

  Medicament({
    this.id,
    required this.nom,
    this.dosage = '',
    this.forme = 'Comprimé',
    this.remarque = '',
    this.stock = 0,
    this.seuilAlerte = 5,
    this.dateExpiration,
    this.photoPath,
    required this.dateDebut,
    this.dateFin,
    this.colorValue = 0xFF0B7A5C,
  });

  bool get isStockEmpty => stock <= 0;

  bool get isStockLow => stock > 0 && stock <= seuilAlerte;

  bool get isStockAlert => stock <= seuilAlerte;

  bool get isExpired {
    if (dateExpiration == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(
        dateExpiration!.year, dateExpiration!.month, dateExpiration!.day);
    return !exp.isAfter(today); // expiré si date <= aujourd'hui
  }

  bool get isExpiringSoon {
    if (dateExpiration == null || isExpired) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(
        dateExpiration!.year, dateExpiration!.month, dateExpiration!.day);
    final diff = exp.difference(today).inDays;
    return diff > 0 && diff <= 7;
  }

  int? get daysUntilExpiration {
    if (dateExpiration == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(
        dateExpiration!.year, dateExpiration!.month, dateExpiration!.day);
    return exp.difference(today).inDays;
  }

  bool get isFinished {
    if (dateFin == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(dateFin!.year, dateFin!.month, dateFin!.day);
    return today.isAfter(end);
  }

  Medicament copyWith({
    int? id,
    String? nom,
    String? dosage,
    String? forme,
    String? remarque,
    int? stock,
    int? seuilAlerte,
    DateTime? dateExpiration,
    bool clearExpiration = false,
    String? photoPath,
    bool clearPhoto = false,
    DateTime? dateDebut,
    DateTime? dateFin,
    bool clearDateFin = false,
    int? colorValue,
  }) {
    return Medicament(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      dosage: dosage ?? this.dosage,
      forme: forme ?? this.forme,
      remarque: remarque ?? this.remarque,
      stock: stock ?? this.stock,
      seuilAlerte: seuilAlerte ?? this.seuilAlerte,
      dateExpiration:
          clearExpiration ? null : (dateExpiration ?? this.dateExpiration),
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      dateDebut: dateDebut ?? this.dateDebut,
      dateFin: clearDateFin ? null : (dateFin ?? this.dateFin),
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'dosage': dosage,
      'forme': forme,
      'remarque': remarque,
      'stock': stock,
      'seuil_alerte': seuilAlerte,
      'date_expiration': dateExpiration?.toIso8601String(),
      'photo_path': photoPath,
      'date_debut': dateDebut.toIso8601String(),
      'date_fin': dateFin?.toIso8601String(),
      'color_value': colorValue,
    };
  }

  factory Medicament.fromMap(Map<String, dynamic> map) {
    return Medicament(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      dosage: map['dosage'] as String? ?? '',
      forme: map['forme'] as String? ?? 'Comprimé',
      remarque: map['remarque'] as String? ?? '',
      stock: map['stock'] as int? ?? 0,
      seuilAlerte: map['seuil_alerte'] as int? ?? 5,
      dateExpiration: map['date_expiration'] != null
          ? DateTime.parse(map['date_expiration'] as String)
          : null,
      photoPath: map['photo_path'] as String?,
      dateDebut: DateTime.parse(map['date_debut'] as String),
      dateFin: map['date_fin'] != null
          ? DateTime.parse(map['date_fin'] as String)
          : null,
      colorValue: (map['color_value'] as int?) ?? 0xFF0B7A5C,
    );
  }
}
