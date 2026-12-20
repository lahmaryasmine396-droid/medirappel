import 'package:flutter_test/flutter_test.dart';
import 'package:medirappel/models/horaire.dart';
import 'package:medirappel/models/medicament.dart';
import 'package:medirappel/models/prise.dart';

void main() {
  test('Medicament stock alerts and expiration checks (F16, F17, R5, R6, R11)',
      () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final expiredMed = Medicament(
      id: 1,
      nom: 'Paracétamol',
      dosage: '1000 mg',
      stock: 5,
      seuilAlerte: 5,
      dateDebut: today.subtract(const Duration(days: 10)),
      dateExpiration: today, // expiré aujourd'hui
    );

    expect(expiredMed.isStockLow, true);
    expect(expiredMed.isStockAlert, true);
    expect(expiredMed.isStockEmpty, false);
    expect(expiredMed.isExpired, true);

    final soonMed = Medicament(
      id: 2,
      nom: 'Amoxicilline',
      stock: 0,
      dateDebut: today,
      dateExpiration: today.add(const Duration(days: 5)),
    );

    expect(soonMed.isStockEmpty, true);
    expect(soonMed.isExpiringSoon, true);
    expect(soonMed.isExpired, false);

    final map = expiredMed.toMap();
    final restored = Medicament.fromMap(map);
    expect(restored.nom, 'Paracétamol');
    expect(restored.seuilAlerte, 5);
    expect(restored.dateExpiration, isNotNull);
  });

  test('Horaire quantiteParPrise and joursFormates', () {
    final h = Horaire(
      id: 10,
      medicamentId: 1,
      heure: 8,
      minute: 30,
      joursSemaine: [1, 3, 5],
      quantiteParPrise: 2,
    );

    expect(h.heureFormatee, '08:30');
    expect(h.joursFormates, 'Lun, Mer, Ven');

    final restored = Horaire.fromMap(h.toMap());
    expect(restored.quantiteParPrise, 2);
    expect(restored.joursSemaine, [1, 3, 5]);
  });

  test('Prise snooze limit R2 (max 3 reports) and StatutPrise.ignore R3', () {
    final p = Prise(
      id: 1,
      medicamentId: 1,
      datePrevue: DateTime.now(),
      statut: StatutPrise.reporte,
      nbReports: 2,
      quantitePrise: 2,
      medicamentNom: 'Paracétamol',
    );
    expect(p.canSnooze, true);
    expect(p.isPending, true);

    final pMax = p.copyWith(nbReports: 3);
    expect(pMax.canSnooze, false);

    final pIgnored = p.copyWith(statut: StatutPrise.ignore);
    expect(pIgnored.isPending, false);
    expect(Prise.fromMap(pIgnored.toMap()).statut, StatutPrise.ignore);
  });
}
