import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);
final ValueNotifier<String> userNameNotifier = ValueNotifier('Yasmine');

class Med {
  final String nom, forme, remarque;
  final int stock;
  final List<String> horaires;
  final Color couleur;
  const Med(this.nom, this.forme, this.stock, this.horaires, this.couleur,
      [this.remarque = 'A prendre après les repas.']);
}

const demoMeds = [
  Med('Paracétamol 500 mg', 'Comprimé', 12, ['08:00', '14:00', '20:00'], AppColors.vertClair),
  Med('Amoxicilline 1 g', 'Gélule', 6, ['14:00'], Colors.blue),
  Med('Vitamine D 1000 UI', 'Comprimé', 4, ['20:00'], Colors.orange),
  Med('Ibuprofène 400 mg', 'Comprimé', 8, ['08:00'], Colors.pink),
];

class Prise {
  final String heure, med, dose, statut;
  const Prise(this.heure, this.med, this.dose, this.statut);
}

const demoPrises = [
  Prise('08:00', 'Paracétamol 500 mg', '1 comprimé', 'pris'),
  Prise('14:00', 'Amoxicilline 1 g', '1 gélule', 'avenir'),
  Prise('20:00', 'Vitamine D 1000 UI', '1 comprimé', 'avenir'),
];

class _PillPainter extends CustomPainter {
  final bool light;
  _PillPainter(this.light);

  @override
  void paint(Canvas c, Size s) {
    final w = s.width;
    final white = light ? AppColors.vertFonce : Colors.white;
    c.save();
    c.translate(w * 0.45, w * 0.46);
    c.rotate(-math.pi / 4);
    final pw = w * 0.64, ph = w * 0.31;
    final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: pw, height: ph),
        Radius.circular(ph / 2));

    // moitié gauche (en bas) : verte
    c.save();
    c.clipRect(Rect.fromLTRB(-pw, -ph, 0, ph));
    c.drawRRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1FAF86), Color(0xFF0E8A66)],
          ).createShader(rect.outerRect));
    // reflet fin
    c.drawLine(
        Offset(-pw * 0.40, -ph * 0.24),
        Offset(-pw * 0.08, -ph * 0.24),
        Paint()
          ..color = Colors.white.withOpacity(0.45)
          ..strokeWidth = w * 0.014
          ..strokeCap = StrokeCap.round);
    c.restore();

    // moitié droite (en haut) : blanche
    c.save();
    c.clipRect(Rect.fromLTRB(0, -ph, pw, ph));
    c.drawRRect(rect, Paint()..color = white);
    c.restore();

    // contour blanc
    c.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.032
          ..color = white);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class LogoBox extends StatelessWidget {
  final double size;
  final bool light;
  const LogoBox({super.key, this.size = 80, this.light = false});

  @override
  Widget build(BuildContext context) {
    final fg = light ? AppColors.vertFonce : Colors.white;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: light
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0B7A55), Color(0xFF06503A)],
              ),
        color: light ? Colors.white : null,
        borderRadius: BorderRadius.circular(size * 0.27),
      ),
      child: Stack(
        children: [
          CustomPaint(size: Size.square(size), painter: _PillPainter(light)),
          Positioned(
            right: size * 0.15,
            bottom: size * 0.13,
            child: Icon(Icons.notifications, size: size * 0.22, color: fg),
          ),
        ],
      ),
    );
  }
}

class StatutChip extends StatelessWidget {
  final String statut;
  const StatutChip(this.statut, {super.key});

  @override
  Widget build(BuildContext context) {
    final Color c = statut == 'pris'
        ? AppColors.vertClair
        : statut == 'manque'
            ? Colors.red
            : Colors.grey;
    final String t = statut == 'pris'
        ? 'Pris'
        : statut == 'manque'
            ? 'Manquée'
            : 'À venir';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(t, style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class PriseTile extends StatelessWidget {
  final Prise p;
  const PriseTile(this.p, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.vertClair.withOpacity(0.15),
          child: const Icon(Icons.medication, color: AppColors.vertClair),
        ),
        title: Text(p.med, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(p.dose.isEmpty ? p.heure : '${p.heure}  •  ${p.dose}',
            style: const TextStyle(fontSize: 12)),
        trailing: StatutChip(p.statut),
      ),
    );
  }
}
