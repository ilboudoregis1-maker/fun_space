import 'dart:math';
import 'package:flutter/material.dart';
import 'commun.dart';

final options = ['🎵 Danser', '🎤 Chanter', '🍦 Manger une glace', '⭐ Faire un défi', '🎬 Choisir un film', '🎲 Autre'];

class PageRoue extends StatefulWidget {
  const PageRoue({super.key});
  @override
  State<PageRoue> createState() => _R();
}

class _R extends State<PageRoue> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  double de = 0, vers = 0;
  String res = '';
  void lancer() {
    if (a.isAnimating) return;
    de = vers % (2 * pi);
    vers = de + 12 * pi + Random().nextDouble() * 2 * pi;
    setState(() => res = '');
    a.forward(from: 0).then((_) {
      final angle = (2 * pi - vers % (2 * pi)) % (2 * pi);
      setState(() => res = options[(angle / (2 * pi / options.length)).floor() % options.length]);
    });
  }

  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        entete(),
        Center(child: Text(t('Roue du hasard 🎯', 'Wheel of chance 🎯'), style: st(22, nuit))),
        const Icon(Icons.arrow_drop_down, size: 48, color: nuit),
        Center(
            child: AnimatedBuilder(
                animation: a,
                builder: (_, __) => Transform.rotate(
                    angle: de + (vers - de) * Curves.easeOutCubic.transform(a.value),
                    child: CustomPaint(size: const Size(300, 300), painter: Disque())))),
        titre(res.isEmpty ? '' : '🎉 $res'),
        FilledButton(onPressed: lancer, child: Text(t('Lancer la roue 🎉', 'Spin the wheel 🎉'))),
        TextButton(
            onPressed: () => saisir(context, t('Nouvelle option', 'New option'), (s) => setState(() { options.add(s); res = ''; de = vers = 0; a.reset(); })),
            child: Text(t('+ Ajouter une option', '+ Add an option'))),
      ]);
}

class Disque extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const couleurs = [Color(0xFFFF3D9A), violet, Color(0xFF2F9BFF), vert, Color(0xFFFF8A1F), Color(0xFFFFC51F)];
    final r = size.width / 2, centre = Offset(r, r), s = 2 * pi / options.length;
    for (var k = 0; k < options.length; k++) {
      final debut = -pi / 2 + k * s;
      canvas.drawArc(Rect.fromCircle(center: centre, radius: r), debut, s, true, Paint()..color = couleurs[k % 6]);
      final txt = TextPainter(
          text: TextSpan(text: options[k].replaceFirst(' ', '\n'), style: st(12)),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr)
        ..layout(maxWidth: 90);
      final pos = centre + Offset(cos(debut + s / 2), sin(debut + s / 2)) * r * 0.65;
      txt.paint(canvas, pos - Offset(txt.width / 2, txt.height / 2));
    }
    canvas.drawCircle(centre, 28, Paint()..color = bleu);
  }

  @override
  bool shouldRepaint(Disque old) => true;
}
