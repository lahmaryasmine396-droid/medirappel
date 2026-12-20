import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/medicament.dart';
import '../models/horaire.dart';
import '../models/prise.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return databaseFactory.openDatabase(
        'medirappel.db',
        options: OpenDatabaseOptions(
          version: 2,
          onCreate: _onCreate,
          onUpgrade: _onUpgrade,
        ),
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'medirappel.db');

    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
        await db.execute('''
          CREATE TABLE medicament (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            dosage TEXT,
            forme TEXT,
            remarque TEXT,
            stock INTEGER DEFAULT 0,
            seuil_alerte INTEGER DEFAULT 5,
            date_expiration TEXT,
            photo_path TEXT,
            date_debut TEXT NOT NULL,
            date_fin TEXT,
            color_value INTEGER DEFAULT 4278942300
          )
        ''');

        await db.execute('''
          CREATE TABLE horaire (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            medicament_id INTEGER NOT NULL,
            heure INTEGER NOT NULL,
            minute INTEGER NOT NULL,
            jours_semaine TEXT NOT NULL,
            actif INTEGER DEFAULT 1,
            quantite_par_prise INTEGER DEFAULT 1,
            FOREIGN KEY (medicament_id) REFERENCES medicament (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE prise (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            medicament_id INTEGER NOT NULL,
            horaire_id INTEGER,
            date_prevue TEXT NOT NULL,
            date_reelle TEXT,
            statut TEXT NOT NULL,
            nb_reports INTEGER DEFAULT 0,
            quantite_prise INTEGER DEFAULT 1,
            medicament_nom TEXT
          )
        ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await _safeAddColumn(db, 'medicament', 'date_expiration TEXT');
          await _safeAddColumn(
              db, 'medicament', 'color_value INTEGER DEFAULT 4278942300');
          await _safeAddColumn(
              db, 'horaire', 'quantite_par_prise INTEGER DEFAULT 1');
          await _safeAddColumn(db, 'prise', 'nb_reports INTEGER DEFAULT 0');
          await _safeAddColumn(db, 'prise', 'quantite_prise INTEGER DEFAULT 1');
          await _safeAddColumn(db, 'prise', 'medicament_nom TEXT');
        }
  }

  Future<void> _safeAddColumn(
      Database db, String table, String columnDef) async {
    try {
      await db.execute('ALTER TABLE $table ADD COLUMN $columnDef');
    } catch (_) {
      // Colonne déjà présente
    }
  }

  // ---------- MEDICAMENTS ----------

  Future<int> insertMedicament(Medicament m) async {
    final db = await database;
    return db.insert('medicament', m.toMap()..remove('id'));
  }

  Future<void> updateMedicament(Medicament m) async {
    final db = await database;
    await db.update('medicament', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  /// Règle R8 : supprime le médicament, ses horaires et ses prises "à venir",
  /// tout en conservant l'historique des prises passées (avec le nom sauvegardé).
  Future<void> deleteMedicament(int id) async {
    final db = await database;
    final med = await getMedicament(id);
    await db.transaction((txn) async {
      if (med != null) {
        await txn.update(
          'prise',
          {'medicament_nom': med.nom},
          where: 'medicament_id = ? AND (medicament_nom IS NULL OR medicament_nom = "")',
          whereArgs: [id],
        );
      }
      await txn.delete(
        'prise',
        where: 'medicament_id = ? AND statut = ?',
        whereArgs: [id, 'aVenir'],
      );
      await txn.delete('horaire', where: 'medicament_id = ?', whereArgs: [id]);
      await txn.delete('medicament', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<List<Medicament>> getMedicaments() async {
    final db = await database;
    final rows = await db.query('medicament', orderBy: 'nom COLLATE NOCASE');
    return rows.map(Medicament.fromMap).toList();
  }

  Future<Medicament?> getMedicament(int id) async {
    final db = await database;
    final rows = await db.query('medicament', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Medicament.fromMap(rows.first);
  }

  /// Section 29.1 : Recherche par nom OU dosage
  Future<List<Medicament>> searchMedicaments(String query) async {
    final db = await database;
    final rows = await db.query(
      'medicament',
      where: 'nom LIKE ? OR dosage LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'nom COLLATE NOCASE',
    );
    return rows.map(Medicament.fromMap).toList();
  }

  Future<void> updateStock(int medicamentId, int newStock) async {
    final db = await database;
    await db.update(
      'medicament',
      {'stock': newStock < 0 ? 0 : newStock},
      where: 'id = ?',
      whereArgs: [medicamentId],
    );
  }

  // ---------- HORAIRES ----------

  Future<int> insertHoraire(Horaire h) async {
    final db = await database;
    return db.insert('horaire', h.toMap()..remove('id'));
  }

  Future<void> deleteHorairesDeMedicament(int medicamentId) async {
    final db = await database;
    await db.delete('horaire',
        where: 'medicament_id = ?', whereArgs: [medicamentId]);
  }

  Future<List<Horaire>> getHoraires(int medicamentId) async {
    final db = await database;
    final rows = await db.query(
      'horaire',
      where: 'medicament_id = ?',
      whereArgs: [medicamentId],
      orderBy: 'heure, minute',
    );
    return rows.map(Horaire.fromMap).toList();
  }

  Future<List<Horaire>> getAllHorairesActifs() async {
    final db = await database;
    final rows = await db.query('horaire', where: 'actif = 1');
    return rows.map(Horaire.fromMap).toList();
  }

  // ---------- PRISES ----------

  Future<int> insertPrise(Prise p) async {
    final db = await database;
    return db.insert('prise', p.toMap()..remove('id'));
  }

  Future<void> updatePrise(Prise p) async {
    final db = await database;
    await db.update('prise', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  Future<Prise?> getPrise(int id) async {
    final db = await database;
    final rows = await db.query('prise', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Prise.fromMap(rows.first);
  }

  Future<List<Prise>> getPrisesDuJour(DateTime jour) async {
    final db = await database;
    final debut = DateTime(jour.year, jour.month, jour.day);
    final fin = debut.add(const Duration(days: 1));
    final rows = await db.query(
      'prise',
      where: 'date_prevue >= ? AND date_prevue < ?',
      whereArgs: [debut.toIso8601String(), fin.toIso8601String()],
      orderBy: 'date_prevue',
    );
    return rows.map(Prise.fromMap).toList();
  }

  Future<List<Prise>> getHistorique({int? medicamentId}) async {
    final db = await database;
    final rows = await db.query(
      'prise',
      where: medicamentId != null ? 'medicament_id = ?' : null,
      whereArgs: medicamentId != null ? [medicamentId] : null,
      orderBy: 'date_prevue DESC',
    );
    return rows.map(Prise.fromMap).toList();
  }

  Future<void> deletePrisesAVenir(int medicamentId) async {
    final db = await database;
    final now = DateTime.now();
    final debutJour = DateTime(now.year, now.month, now.day);
    await db.delete(
      'prise',
      where: 'medicament_id = ? AND statut = ? AND date_prevue >= ?',
      whereArgs: [medicamentId, 'aVenir', debutJour.toIso8601String()],
    );
  }

  Future<bool> priseExiste(int horaireId, DateTime datePrevue) async {
    final db = await database;
    final rows = await db.query(
      'prise',
      where: 'horaire_id = ? AND date_prevue = ?',
      whereArgs: [horaireId, datePrevue.toIso8601String()],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  // ---------- SAUVEGARDE / RESTAURATION (Section 29.5 & R13) ----------

  Future<Map<String, dynamic>> exportAllData() async {
    final db = await database;
    final meds = await db.query('medicament');
    final horaires = await db.query('horaire');
    final prises = await db.query('prise');
    return {
      'version': 2,
      'exported_at': DateTime.now().toIso8601String(),
      'medicament': meds,
      'horaire': horaires,
      'prise': prises,
    };
  }

  Future<void> importAllData(Map<String, dynamic> data) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('prise');
      await txn.delete('horaire');
      await txn.delete('medicament');

      final meds = (data['medicament'] as List<dynamic>? ?? []);
      for (final row in meds) {
        await txn.insert('medicament', Map<String, dynamic>.from(row as Map));
      }

      final horaires = (data['horaire'] as List<dynamic>? ?? []);
      for (final row in horaires) {
        await txn.insert('horaire', Map<String, dynamic>.from(row as Map));
      }

      final prises = (data['prise'] as List<dynamic>? ?? []);
      for (final row in prises) {
        await txn.insert('prise', Map<String, dynamic>.from(row as Map));
      }
    });
  }
}
