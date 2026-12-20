import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/horaire.dart';
import '../models/medicament.dart';
import '../models/prise.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String actionPris = 'PRIS';
  static const String actionReporter = 'REPORTER';
  static const String actionIgnorer = 'IGNORER';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  final StreamController<NotificationResponse> reponses =
      StreamController<NotificationResponse>.broadcast();

  bool _initialise = false;
  bool vibrationActive = true;

  Future<void> init() async {
    if (_initialise) return;
    if (kIsWeb) {
      _initialise = true;
      return;
    }

    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Africa/Tunis'));
    } catch (_) {}

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);

    try {
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (r) => reponses.add(r),
      );

      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      await android?.requestExactAlarmsPermission();
      await android?.requestFullScreenIntentPermission();
    } catch (_) {}

    _initialise = true;
  }

  NotificationDetails _detailsAlarm() {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'medirappel_alarm',
        'Rappels de médicaments',
        channelDescription: 'Alarme sonore pour prendre vos médicaments',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: vibrationActive,
        vibrationPattern: vibrationActive
            ? Int64List.fromList([0, 800, 500, 800, 500, 800])
            : null,
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        fullScreenIntent: true,
        visibility: NotificationVisibility.public,
        ongoing: true,
        autoCancel: false,
        timeoutAfter: 120000,
        additionalFlags: Int32List.fromList([4]),
        enableLights: true,
        actions: const <AndroidNotificationAction>[
          AndroidNotificationAction(actionPris, 'Pris',
              showsUserInterface: true),
          AndroidNotificationAction(actionReporter, 'Reporter',
              showsUserInterface: true),
          AndroidNotificationAction(actionIgnorer, 'Ignorer',
              showsUserInterface: true),
        ],
      ),
    );
  }

  NotificationDetails _detailsSimple() {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'medirappel_channel',
        'Alertes MediRappel',
        channelDescription:
            'Alertes de stock faible, expiration et prises oubliées',
        importance: Importance.high,
        priority: Priority.high,
        enableVibration: vibrationActive,
      ),
    );
  }

  int _idNotif(int horaireId, int jour) => horaireId * 10 + jour;

  tz.TZDateTime _prochaineOccurrence(Horaire h, int jour) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, h.heure, h.minute);
    while (date.weekday != jour || date.isBefore(now)) {
      date = date.add(const Duration(days: 1));
    }
    return date;
  }

  /// Programme un rappel hebdomadaire pour chaque jour actif de l'horaire
  Future<void> programmerHoraire(Medicament m, Horaire h) async {
    if (kIsWeb || !h.actif || h.id == null) return;
    if (m.isExpired || m.isFinished) return;

    for (final jour in h.joursSemaine) {
      try {
        await _plugin.zonedSchedule(
          id: _idNotif(h.id!, jour),
          title: '⏰ MediRappel',
          body:
              'Il est temps de prendre ${m.nom} ${m.dosage} (${h.quantiteParPrise} ${m.forme.toLowerCase()}(s))'
                  .trim(),
          scheduledDate: _prochaineOccurrence(h, jour),
          notificationDetails: _detailsAlarm(),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: '${m.id}|${h.id}',
        );
      } catch (_) {}
    }
  }

  Future<void> annulerHoraire(Horaire h) async {
    if (kIsWeb || h.id == null) return;
    for (var jour = 1; jour <= 7; jour++) {
      try {
        await _plugin.cancel(id: _idNotif(h.id!, jour));
      } catch (_) {}
    }
  }

  /// Rappel unique (utilisé pour "Reporter")
  Future<void> programmerRappelUnique({
    required int id,
    required String corps,
    required Duration dans,
    String? payload,
  }) async {
    if (kIsWeb) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: '⏰ MediRappel (Reporté)',
        body: corps,
        scheduledDate: tz.TZDateTime.now(tz.local).add(dans),
        notificationDetails: _detailsAlarm(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );
    } catch (_) {}
  }

  /// F16 : Notification de stock faible / épuisé
  Future<void> alerteStockFaible(Medicament m, int restant) async {
    try {
      final titre =
          restant <= 0 ? '🚨 Stock épuisé : ${m.nom}' : '⚠️ Stock faible : ${m.nom}';
      final corps = restant <= 0
          ? 'Votre stock de ${m.nom} est épuisé. Pensez à le renouveler.'
          : 'Attention ! Il ne reste que $restant ${m.forme.toLowerCase()}(s) de ${m.nom}. Pensez à renouveler votre stock.';
      await _plugin.show(
        id: 900000 + (m.id ?? 0),
        title: titre,
        body: corps,
        notificationDetails: _detailsSimple(),
      );
    } catch (_) {}
  }

  /// F17 : Notification de date d'expiration (bientôt expiré ou expiré)
  Future<void> alerteExpiration(Medicament m, {required bool estExpire}) async {
    try {
      final titre = estExpire
          ? '⛔ Médicament expiré : ${m.nom}'
          : '⏳ Expiration proche : ${m.nom}';
      final corps = estExpire
          ? '${m.nom} a atteint sa date d\'expiration. Veuillez le vérifier ou le remplacer.'
          : 'Attention ! ${m.nom} arrive bientôt à expiration (${m.daysUntilExpiration ?? 0} jour(s)).';
      await _plugin.show(
        id: 950000 + (m.id ?? 0),
        title: titre,
        body: corps,
        notificationDetails: _detailsSimple(),
      );
    } catch (_) {}
  }

  /// F18 / R12 : Notification unique de prise oubliée (après 60 min)
  Future<void> alertePriseOubliee(String nomMed, Prise p) async {
    try {
      final heure =
          '${p.datePrevue.hour.toString().padLeft(2, '0')}:${p.datePrevue.minute.toString().padLeft(2, '0')}';
      await _plugin.show(
        id: 700000 + (p.id ?? 0),
        title: '❗ Prise oubliée : $nomMed',
        body:
            'La prise de $nomMed prévue à $heure n\'a pas été confirmée dans le délai de 60 minutes.',
        notificationDetails: _detailsSimple(),
      );
    } catch (_) {}
  }

  /// Test immédiat depuis les paramètres
  Future<void> testerNotification() async {
    try {
      await _plugin.show(
        id: 999999,
        title: '✅ MediRappel : Test réussi',
        body: 'Vos notifications et rappels sont bien configurés !',
        notificationDetails: _detailsSimple(),
      );
    } catch (_) {}
  }

  Future<NotificationAppLaunchDetails?> lancementDetails() async {
    if (kIsWeb) return null;
    try {
      return await _plugin.getNotificationAppLaunchDetails();
    } catch (_) {
      return null;
    }
  }

  Future<void> annulerTout() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
