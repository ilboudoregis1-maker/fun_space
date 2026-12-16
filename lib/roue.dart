import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'commun.dart';
import 'gages.dart';

class PageRoue extends StatefulWidget {
  const PageRoue({super.key});
  @override
  State<PageRoue> createState() => _R();
}

class _R extends State<PageRoue> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 5));
  String cat = gages.keys.first;
  late List<String> lot = tirage();
  double de = 0, vers = 0;
  int dernier = 0;
  List<String> tirage() => ([...gages[cat]!]..shuffle()).take(12).toList();
  double get angle => de + (vers - de) * Curves.easeOutQuart.transform(a.value);
  int get vise => (((2 * pi - angle % (2 * pi)) % (2 * pi)) / (2 * pi / lot.length)).floor() % lot.length;

  @override
  void initState() {
    super.initState();
    a.addListener(() {
      if (vise != dernier) HapticFeedback.selectionClick();
      dernier = vise;
    });
  }

  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  void changer(String c) {
    if (a.isAnimating) return;
    setState(() {
      cat = c;
      lot = tirage();
      de = vers = 0;
      a.reset();
    });
  }

  void lancer() {
    if (a.isAnimating) return;
    de = vers % (2 * pi);
    vers = de + 16 * pi + Random().nextDouble() * 2 * pi;
    a.forward(from: 0).then((_) {
      if (mounted) gagne(lot[vise]);
    });
  }

  String texte(String v) => v.split('|')[langue.value == 'fr' ? 1 : 2];

  void gagne(String v) {
    HapticFeedback.heavyImpact();
    showDialog(
        context: context,
        builder: (d) => TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.3, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, s, c) => Transform.scale(scale: s, child: c),
            child: AlertDialog(
                title: Text('${v.split('|')[0]} 🎉', textAlign: TextAlign.center, style: st(60, nuit)),
                content: Text(texte(v), textAlign: TextAlign.center, style: st(22, nuit)),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(d), child: Text(t('Passer', 'Skip'))),
                  FilledButton(
                      onPressed: () {
                        publier('🎡 ${texte(v)}');
                        Navigator.pop(d);
                      },
                      child: Text(t('Publier', 'Post'))),
                ])));
  }

  void modifier() {
    final liste = gages[cat]!;
    showModalBottomSheet(
        context: context,
        builder: (d) => StatefulBuilder(
            builder: (_, maj) => ListView(children: [
                  ListTile(
                      leading: const Icon(Icons.add_circle, color: bleu),
                      title: Text(t('Écrire un gage', 'Write a dare')),
                      onTap: () => saisir(context, t('Nouveau gage', 'New dare'), (s) {
                            final x = s.replaceAll('|', ' ');
                            maj(() => liste.insert(0, '✨|$x|$x'));
                          })),
                  for (final v in liste)
                    ListTile(
                        leading: Text(v.split('|')[0]),
                        title: Text(texte(v)),
                        trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: liste.length > 2 ? () => maj(() => liste.remove(v)) : null)),
                ]))).then((_) => changer(cat));
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        entete(),
        SizedBox(
            height: 46,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final c in gages.keys)
                Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(l(c)), selected: c == cat, onSelected: (_) => changer(c)))
            ])),
        const SizedBox(height: 12),
        Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: neon(cat.startsWith('🔥') ? const Color(0xFFB5124F) : nuit),
            child: Column(children: [
              const Icon(Icons.arrow_drop_down_circle, color: Colors.amber, size: 38),
              Presse(
                  onTap: lancer,
                  child: AnimatedBuilder(
                      animation: a,
                      builder: (_, __) => SizedBox(
                          width: 310,
                          height: 310,
                          child: Stack(alignment: Alignment.center, children: [
                            Transform.rotate(angle: angle, child: CustomPaint(size: const Size(284, 284), painter: Disque(lot))),
                            CustomPaint(size: const Size(310, 310), painter: Lampes((a.value * 60).floor())),
                            Container(width: 74, height: 74, alignment: Alignment.center, decoration: neon(bleu).copyWith(borderRadius: BorderRadius.circular(40), border: Border.all(color: Colors.white, width: 4)), child: Text('GO', style: st(24))),
                          ])))),
            ])),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          OutlinedButton.icon(onPressed: () => changer(cat), icon: const Icon(Icons.shuffle), label: Text(t('Mélanger', 'Shuffle'))),
          FilledButton.icon(onPressed: modifier, icon: const Icon(Icons.edit), label: Text(t('Modifier', 'Edit'))),
        ]),
      ]);
}

class Disque extends CustomPainter {
  final List<String> lot;
  Disque(this.lot);
  @override
  void paint(Canvas canvas, Size size) {
    const tons = [Color(0xFFFF3D9A), violet, Color(0xFF2F9BFF), vert, Color(0xFFFF8A1F), Color(0xFFFFC51F)];
    final r = size.width / 2, s = 2 * pi / lot.length;
    final zone = Rect.fromCircle(center: Offset(r, r), radius: r);
    canvas.translate(r, r);
    for (var k = 0; k < lot.length; k++) {
      final c = tons[k % 6];
      canvas.drawArc(zone.shift(Offset(-r, -r)), -pi / 2 + k * s, s, true,
          Paint()..shader = RadialGradient(colors: [Color.lerp(c, Colors.white, 0.6)!, c]).createShader(zone.shift(Offset(-r, -r))));
      final p = TextPainter(text: TextSpan(text: lot[k].split('|')[0], style: const TextStyle(fontSize: 26)), textDirection: TextDirection.ltr)..layout();
      canvas.save();
      canvas.rotate((k + 0.5) * s);
      p.paint(canvas, Offset(-p.width / 2, -r * 0.82));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(Disque old) => true;
}

class Lampes extends CustomPainter {
  final int phase;
  Lampes(this.phase);
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2, c = Offset(r, r);
    canvas.drawCircle(c, r - 7, Paint()..style = PaintingStyle.stroke..strokeWidth = 13..color = const Color(0xFF101B52));
    for (var k = 0; k < 24; k++) {
      final x = k * pi / 12;
      canvas.drawCircle(c + Offset(cos(x), sin(x)) * (r - 7), 4, Paint()..color = (k + phase).isEven ? Colors.amber : Colors.white);
    }
  }

  @override
  bool shouldRepaint(Lampes old) => old.phase != phase;
}
