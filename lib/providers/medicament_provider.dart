import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/horaire.dart';
import '../models/medicament.dart';
import '../models/prise.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class MedicamentProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  final NotificationService _notif = NotificationService.instance;

  List<Medicament> medicaments = [];
  Map<int, List<Horaire>> horairesParMed = {};
  List<Prise> prisesDuJour = [];
  List<Prise> prisesAujourdHui = [];
  DateTime jourSelectionne = DateTime.now();
  String recherche = '';

  // Paramètres
  bool modeSombre = false;
  bool notificationsActives = true;
  bool vibrationActive = true;
  int dureeReportMinutes = 10;
  String langue = 'fr'; // 'fr' ou 'ar'
  double tailleTexte = 1.0; // 1.0, 1.15, 1.3
  String? pinCode; // null = désactivé

  StreamSubscription<NotificationResponse>? _sub;

  // ---------- INITIALISATION ----------

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    modeSombre = prefs.getBool('mode_sombre') ?? false;
    notificationsActives = prefs.getBool('notifications') ?? true;
    vibrationActive = prefs.getBool('vibration') ?? true;
    dureeReportMinutes = prefs.getInt('duree_report') ?? 10;
    langue = prefs.getString('langue') ?? 'fr';
    tailleTexte = prefs.getDouble('taille_texte') ?? 1.0;
    pinCode = prefs.getString('pin_code');

    _notif.vibrationActive = vibrationActive;
    await _notif.init();
    _sub = _notif.reponses.stream.listen(_traiterReponse);

    await rafraichirTout();

    final lancement = await _notif.lancementDetails();
    final rep = lancement?.notificationResponse;
    if (lancement?.didNotificationLaunchApp == true && rep != null) {
      await _traiterReponse(rep);
    }
  }

  Future<void> rafraichirTout() async {
    await chargerMedicaments();
    await _chargerTousHoraires();
    await genererPrisesDuJour(DateTime.now());
    await _marquerManquesPassees();
    prisesAujourdHui = await _db.getPrisesDuJour(DateTime.now());
    await chargerPrisesDuJour(jourSelectionne);
    await _verifierExpirations();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  // ---------- PARAMETRES ----------

  Future<void> setModeSombre(bool v) async {
    modeSombre = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mode_sombre', v);
    notifyListeners();
  }

  Future<void> setNotificationsActives(bool v) async {
    notificationsActives = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', v);
    if (v) {
      await reprogrammerTout();
    } else {
      await _notif.annulerTout();
    }
    notifyListeners();
  }

  Future<void> setVibrationActive(bool v) async {
    vibrationActive = v;
    _notif.vibrationActive = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibration', v);
    if (notificationsActives) {
      await reprogrammerTout();
    }
    notifyListeners();
  }

  Future<void> setDureeReport(int minutes) async {
    dureeReportMinutes = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('duree_report', minutes);
    notifyListeners();
  }

  Future<void> setLangue(String code) async {
    langue = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('langue', code);
    notifyListeners();
  }

  Future<void> setTailleTexte(double scale) async {
    tailleTexte = scale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('taille_texte', scale);
    notifyListeners();
  }

  Future<void> setPinCode(String? pin) async {
    pinCode = pin;
    final prefs = await SharedPreferences.getInstance();
    if (pin == null || pin.isEmpty) {
      await prefs.remove('pin_code');
      pinCode = null;
    } else {
      await prefs.setString('pin_code', pin);
    }
    notifyListeners();
  }

  // ---------- MEDICAMENTS ----------

  Future<void> chargerMedicaments() async {
    medicaments = recherche.isEmpty
        ? await _db.getMedicaments()
        : await _db.searchMedicaments(recherche);
    notifyListeners();
  }

  Future<void> _chargerTousHoraires() async {
    horairesParMed.clear();
    final all = await _db.getAllHorairesActifs();
    for (final h in all) {
      horairesParMed.putIfAbsent(h.medicamentId, () => []).add(h);
    }
  }

  Future<void> rechercher(String texte) async {
    recherche = texte.trim();
    await chargerMedicaments();
  }

  Future<List<Horaire>> horairesDe(int medicamentId) =>
      _db.getHoraires(medicamentId);

  Future<Medicament?> medicamentParId(int id) => _db.getMedicament(id);

  Medicament? medicamentSync(int id) {
    for (final m in medicaments) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// F20 : Estime le nombre de jours restants de stock selon les horaires actifs
  int? estimerJoursStockRestants(Medicament m) {
    if (m.id == null || m.stock <= 0) return m.stock <= 0 ? 0 : null;
    final hs = horairesParMed[m.id] ?? [];
    if (hs.isEmpty) return null;

    double consoHebdo = 0;
    for (final h in hs) {
      if (!h.actif) continue;
      final nbJours = h.joursSemaine.isEmpty ? 7 : h.joursSemaine.length;
      consoHebdo += nbJours * h.quantiteParPrise;
    }
    if (consoHebdo <= 0) return null;
    final consoJour = consoHebdo / 7.0;
    return (m.stock / consoJour).floor();
  }

  Future<void> ajouterMedicament(Medicament m, List<Horaire> horaires) async {
    final id = await _db.insertMedicament(m);
    final medAvecId = m.copyWith(id: id);

    for (final h in horaires) {
      final hId = await _db.insertHoraire(h.copyWith(medicamentId: id));
      if (notificationsActives && !medAvecId.isExpired && !medAvecId.isFinished) {
        await _notif.programmerHoraire(
          medAvecId,
          h.copyWith(id: hId, medicamentId: id),
        );
      }
    }

    await rafraichirTout();
  }

  Future<void> modifierMedicament(Medicament m, List<Horaire> horaires) async {
    // R9 : annuler anciens rappels et remplacer par les nouveaux
    final anciens = await _db.getHoraires(m.id!);
    for (final h in anciens) {
      await _notif.annulerHoraire(h);
    }
    await _db.deleteHorairesDeMedicament(m.id!);
    await _db.deletePrisesAVenir(m.id!);
    await _db.updateMedicament(m);

    for (final h in horaires) {
      final hId = await _db.insertHoraire(h.copyWith(medicamentId: m.id!));
      if (notificationsActives && !m.isExpired && !m.isFinished) {
        await _notif.programmerHoraire(
          m,
          h.copyWith(id: hId, medicamentId: m.id!),
        );
      }
    }

    // Réinitialiser le flag d'alerte stock si rechargé au-dessus du seuil
    if (m.stock > m.seuilAlerte) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('low_stock_notified_${m.id}');
    }

    await rafraichirTout();
  }

  Future<void> rechargerStock(int medicamentId, int quantiteAjoutee) async {
    final m = await _db.getMedicament(medicamentId);
    if (m == null || quantiteAjoutee <= 0) return;
    final nouveauStock = m.stock + quantiteAjoutee;
    await _db.updateStock(medicamentId, nouveauStock);

    // 27.1 : Si le stock repasse au-dessus du seuil, réautoriser l'alerte future
    if (nouveauStock > m.seuilAlerte) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('low_stock_notified_$medicamentId');
    }
    await rafraichirTout();
  }

  /// R8 : Suppression supprime horaires et rappels programmés, mais conserve l'historique
  Future<void> supprimerMedicament(int id) async {
    final horaires = await _db.getHoraires(id);
    for (final h in horaires) {
      await _notif.annulerHoraire(h);
    }
    await _db.deleteMedicament(id);
    await rafraichirTout();
  }

  Future<void> reprogrammerTout() async {
    final horaires = await _db.getAllHorairesActifs();
    for (final h in horaires) {
      final m = await _db.getMedicament(h.medicamentId);
      if (m != null && !m.isExpired && !m.isFinished) {
        await _notif.programmerHoraire(m, h);
      }
    }
  }

  // ---------- PRISES & REGLES R1 - R12 ----------

  Future<void> chargerPrisesDuJour(DateTime jour) async {
    jourSelectionne = jour;
    prisesDuJour = await _db.getPrisesDuJour(jour);
    if (_estMemeJour(jour, DateTime.now())) {
      prisesAujourdHui = prisesDuJour;
    }
    notifyListeners();
  }

  bool _estMemeJour(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Crée les prises prévues d'un jour à partir des horaires actifs
  /// R7 : rien après dateFin ; R11 : rien si médicament expiré
  Future<void> genererPrisesDuJour(DateTime jour) async {
    final horaires = await _db.getAllHorairesActifs();
    final jourSansHeure = DateTime(jour.year, jour.month, jour.day);

    for (final h in horaires) {
      if (!h.joursSemaine.contains(jour.weekday)) continue;
      final m = await _db.getMedicament(h.medicamentId);
      if (m == null) continue;
      if (m.isExpired) continue; // R11

      final debut =
          DateTime(m.dateDebut.year, m.dateDebut.month, m.dateDebut.day);
      if (jourSansHeure.isBefore(debut)) continue;
      if (m.dateFin != null) {
        final fin =
            DateTime(m.dateFin!.year, m.dateFin!.month, m.dateFin!.day);
        if (jourSansHeure.isAfter(fin)) continue; // R7
      }

      final datePrevue =
          DateTime(jour.year, jour.month, jour.day, h.heure, h.minute);
      if (!await _db.priseExiste(h.id!, datePrevue)) {
        await _db.insertPrise(Prise(
          medicamentId: m.id!,
          horaireId: h.id,
          datePrevue: datePrevue,
          quantitePrise: h.quantiteParPrise,
          medicamentNom: m.nom,
        ));
      }
    }
  }

  /// R1 & F18 & R12 : Prise sans réponse après 60 minutes -> Manqué + notification unique
  Future<void> _marquerManquesPassees() async {
    final aujourdhui = await _db.getPrisesDuJour(DateTime.now());
    final limite = DateTime.now().subtract(const Duration(minutes: 60));
    final prefs = await SharedPreferences.getInstance();

    for (final p in aujourdhui) {
      if ((p.statut == StatutPrise.aVenir || p.statut == StatutPrise.reporte) &&
          p.datePrevue.isBefore(limite)) {
        await _db.updatePrise(p.copyWith(statut: StatutPrise.manque));

        final notifKey = 'missed_notified_${p.id}';
        final alreadySent = prefs.getBool(notifKey) ?? false;
        if (!alreadySent && notificationsActives && p.id != null) {
          final m = await _db.getMedicament(p.medicamentId);
          await _notif.alertePriseOubliee(
              m?.nom ?? p.medicamentNom ?? 'Médicament', p);
          await prefs.setBool(notifKey, true);
        }
      }
    }
  }

  /// F17 : Alerte 7 jours avant expiration ou le jour d'expiration (1 fois par palier)
  Future<void> _verifierExpirations() async {
    if (!notificationsActives) return;
    final prefs = await SharedPreferences.getInstance();
    for (final m in medicaments) {
      if (m.id == null || m.dateExpiration == null) continue;
      if (m.isExpired) {
        final key = 'exp_notified_${m.id}';
        if (!(prefs.getBool(key) ?? false)) {
          await _notif.alerteExpiration(m, estExpire: true);
          await prefs.setBool(key, true);
        }
      } else if (m.isExpiringSoon) {
        final key = 'exp_soon_notified_${m.id}';
        if (!(prefs.getBool(key) ?? false)) {
          await _notif.alerteExpiration(m, estExpire: false);
          await prefs.setBool(key, true);
        }
      }
    }
  }

  /// R4 & R10 & F16 : Confirmer "Pris" (une seule fois) et diminuer le stock de quantitePrise
  Future<void> marquerPris(Prise p) async {
    if (!p.isPending) return; // R10

    await _db.updatePrise(
        p.copyWith(statut: StatutPrise.pris, dateReelle: DateTime.now()));

    final m = await _db.getMedicament(p.medicamentId);
    if (m != null && m.stock > 0) {
      final nouveau = (m.stock - p.quantitePrise).clamp(0, 999999);
      await _db.updateStock(m.id!, nouveau);

      // 27.1 : Notification stock faible envoyée une seule fois lors du passage sous le seuil
      if (nouveau <= m.seuilAlerte && notificationsActives) {
        final prefs = await SharedPreferences.getInstance();
        final key = 'low_stock_notified_${m.id}';
        if (!(prefs.getBool(key) ?? false)) {
          await _notif.alerteStockFaible(m, nouveau);
          await prefs.setBool(key, true);
        }
      }
    }

    await chargerMedicaments();
    prisesAujourdHui = await _db.getPrisesDuJour(DateTime.now());
    await chargerPrisesDuJour(jourSelectionne);
  }

  /// R3 : "Ignorer" enregistre la prise avec le statut Ignoré sans modifier le stock
  Future<void> ignorerPrise(Prise p) async {
    if (!p.isPending) return;
    await _db.updatePrise(p.copyWith(statut: StatutPrise.ignore));
    prisesAujourdHui = await _db.getPrisesDuJour(DateTime.now());
    await chargerPrisesDuJour(jourSelectionne);
  }

  Future<void> marquerManque(Prise p) async {
    if (!p.isPending) return;
    await _db.updatePrise(p.copyWith(statut: StatutPrise.manque));
    prisesAujourdHui = await _db.getPrisesDuJour(DateTime.now());
    await chargerPrisesDuJour(jourSelectionne);
  }

  /// R2 : Maximum 3 reports de dureeReportMinutes (10 min par défaut)
  Future<bool> reporter(Prise p) async {
    if (!p.isPending || !p.canSnooze) return false;

    final nextReports = p.nbReports + 1;
    final newTime = DateTime.now().add(Duration(minutes: dureeReportMinutes));
    await _db.updatePrise(p.copyWith(
      statut: StatutPrise.reporte,
      nbReports: nextReports,
      datePrevue: newTime,
    ));

    final m = await _db.getMedicament(p.medicamentId);
    if (notificationsActives) {
      await _notif.programmerRappelUnique(
        id: 800000 + (p.id ?? 0),
        corps:
            'Rappel reporté ($nextReports/3) : ${m?.nom ?? p.medicamentNom ?? 'médicament'}',
        dans: Duration(minutes: dureeReportMinutes),
        payload: 'PRISE|${p.id}',
      );
    }

    prisesAujourdHui = await _db.getPrisesDuJour(DateTime.now());
    await chargerPrisesDuJour(jourSelectionne);
    return true;
  }

  // ---------- REPONSES AUX NOTIFICATIONS ----------

  Future<void> _traiterReponse(NotificationResponse r) async {
    final payload = r.payload;
    if (payload == null) return;
    final parts = payload.split('|');
    if (parts.length != 2) return;

    Prise? prise;
    if (parts[0] == 'PRISE') {
      prise = await _db.getPrise(int.parse(parts[1]));
    } else {
      final horaireId = int.parse(parts[1]);
      final now = DateTime.now();
      await genererPrisesDuJour(now);
      final prises = await _db.getPrisesDuJour(now);
      final candidates = prises.where((p) => p.horaireId == horaireId).toList();
      if (candidates.isNotEmpty) {
        candidates.sort((a, b) => (a.datePrevue.difference(now).inMinutes.abs())
            .compareTo(b.datePrevue.difference(now).inMinutes.abs()));
        prise = candidates.first;
      }
    }
    if (prise == null) return;

    switch (r.actionId) {
      case NotificationService.actionPris:
        await marquerPris(prise);
        break;
      case NotificationService.actionReporter:
        await reporter(prise);
        break;
      case NotificationService.actionIgnorer:
        await ignorerPrise(prise);
        break;
    }
  }

  // ---------- HISTORIQUE / STATS (F14, F19) ----------

  Future<List<Prise>> historique({int? medicamentId}) =>
      _db.getHistorique(medicamentId: medicamentId);

  Future<Map<String, int>> statistiquesPeriode({int jours = 7}) async {
    final toutes = await _db.getHistorique();
    final debut = DateTime.now().subtract(Duration(days: jours));
    int prises = 0;
    int manquees = 0;
    int reportees = 0;
    int ignorees = 0;

    for (final p in toutes) {
      if (p.datePrevue.isBefore(debut)) continue;
      switch (p.statut) {
        case StatutPrise.pris:
          prises++;
          break;
        case StatutPrise.manque:
          manquees++;
          break;
        case StatutPrise.reporte:
          reportees++;
          break;
        case StatutPrise.ignore:
          ignorees++;
          break;
        case StatutPrise.aVenir:
          break;
      }
    }

    final totalEvalue = prises + manquees + ignorees;
    final taux = totalEvalue == 0 ? 100 : ((prises * 100) / totalEvalue).round();

    return {
      'prises': prises,
      'manquees': manquees,
      'reportees': reportees,
      'ignorees': ignorees,
      'taux': taux,
    };
  }

  Future<Map<String, int>> statistiquesSemaine() =>
      statistiquesPeriode(jours: 7);
}
