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
  int parts = memoire.getInt('parts') ?? 12;
  int palette = memoire.getInt('palette') ?? 0;
  List<String> tirage() => ([...gages[cat]!]..shuffle()).take(parts).toList();
  List<String> debut() => gages[cat]!.take(parts).toList();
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
      lot = debut();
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
    gagner(2);
    showDialog(
        context: context,
        builder: (d) => TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.3, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, s, c) => Transform.scale(scale: s, child: c),
            child: AlertDialog(
                title: Text('${v.split('|')[0]} 🎉', textAlign: TextAlign.center, style: st(60, clair)),
                content: Text(texte(v), textAlign: TextAlign.center, style: st(22, clair)),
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

  void recharge() {
    if (!mounted) return;
    setState(() {
      if (!gages.containsKey(cat)) cat = gages.keys.first;
      lot = debut();
      de = vers = 0;
      a.reset();
    });
  }

  void ecrire(StateSetter maj, {String? ancien}) {
    final liste = gages[cat]!;
    final morceaux = ancien?.split('|');
    saisir(context, t('Gage (tu peux commencer par un emoji suivi d’un espace)', 'Dare (you may start with an emoji and a space)'), (s) {
      var x = s.replaceAll('|', ' ').replaceAll('\n', ' ');
      var emoji = morceaux?[0] ?? '✨';
      final premier = x.split(' ').first;
      if (x.contains(' ') && premier.runes.first > 0x2000) {
        emoji = premier;
        x = x.substring(premier.length).trim();
      }
      final v = '$emoji|$x|$x';
      maj(() {
        if (ancien == null) {
          liste.insert(0, v);
        } else {
          final k = liste.indexOf(ancien);
          if (k >= 0) liste[k] = v;
        }
      });
      garderGages();
    }, morceaux == null ? '' : '${morceaux[0]} ${texte(ancien!)}');
  }

  void nouvelleCategorie() => saisir(context, t('Nom de ta catégorie', 'Name of your category'), (s) {
        final nom = '⭐ ${couper(s.replaceAll('|', ' '), 20)}';
        gages.putIfAbsent(nom, () => ['🎤|Chante un refrain|Sing a chorus', '🕺|Danse 30 s|Dance for 30 s']);
        garderGages();
        cat = nom;
        recharge();
      });

  void modifier() {
    if (a.isAnimating) return;
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (d) => StatefulBuilder(builder: (_, maj) {
              final liste = gages[cat]!;
              return SizedBox(
                  height: MediaQuery.of(context).size.height * 0.8,
                  child: ListView(padding: const EdgeInsets.all(12), children: [
                    Text(l(cat), style: st(20, clair)),
                    const SizedBox(height: 8),
                    Text('${t('Cases sur la roue', 'Wheel slices')} : $parts', style: st(13, doux)),
                    Slider(
                        min: 4,
                        max: 12,
                        divisions: 8,
                        value: parts.toDouble(),
                        onChanged: (v) {
                          maj(() => parts = v.round());
                          memoire.setInt('parts', parts);
                        }),
                    Wrap(spacing: 8, children: [
                      for (var k = 0; k < palettes.length; k++)
                        ChoiceChip(
                            avatar: CircleAvatar(backgroundColor: palettes[k][0]),
                            label: Text(t(nomsFr[k], nomsEn[k])),
                            selected: palette == k,
                            onSelected: (_) {
                              maj(() => palette = k);
                              memoire.setInt('palette', k);
                            }),
                    ]),
                    ListTile(
                        leading: const Icon(Icons.add_circle, color: cyan),
                        title: Text(t('Écrire un gage', 'Write a dare')),
                        onTap: () => ecrire(maj)),
                    for (final v in liste)
                      ListTile(
                          leading: Text(v.split('|')[0], style: const TextStyle(fontSize: 22)),
                          title: Text(texte(v)),
                          onTap: () => ecrire(maj, ancien: v),
                          trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: liste.length > 2
                                  ? () {
                                      maj(() => liste.remove(v));
                                      garderGages();
                                    }
                                  : null)),
                    const Divider(),
                    if (origine.containsKey(cat))
                      OutlinedButton.icon(
                          onPressed: () => maj(() => reinitialiser(cat)),
                          icon: const Icon(Icons.restore),
                          label: Text(t('Réinitialiser cette section', 'Reset this section')))
                    else
                      OutlinedButton.icon(
                          onPressed: () {
                            gages.remove(cat);
                            garderGages();
                            cat = gages.keys.first;
                            Navigator.pop(d);
                          },
                          icon: const Icon(Icons.delete_forever),
                          label: Text(t('Supprimer ma catégorie', 'Delete my category'))),
                    TextButton(
                        onPressed: () {
                          toutReinitialiser();
                          parts = 12;
                          palette = 0;
                          memoire.remove('parts');
                          memoire.remove('palette');
                          cat = gages.keys.first;
                          Navigator.pop(d);
                        },
                        child: Text(t('Tout réinitialiser', 'Reset everything'))),
                  ]));
            })).then((_) => recharge());
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        entete(),
        SizedBox(
            height: 46,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final c in gages.keys)
                Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(l(c)), selected: c == cat, onSelected: (_) => changer(c))),
              ActionChip(avatar: const Icon(Icons.add, size: 18), label: Text(t('Ma catégorie', 'My category')), onPressed: nouvelleCategorie),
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
                      builder: (_, __) => FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                              width: 310,
                              height: 310,
                              child: Stack(alignment: Alignment.center, children: [
                                Transform.rotate(angle: angle, child: CustomPaint(size: const Size(284, 284), painter: Disque(lot, palettes[palette % palettes.length]))),
                                CustomPaint(size: const Size(310, 310), painter: Lampes((a.value * 60).floor())),
                                Container(width: 74, height: 74, alignment: Alignment.center, decoration: neon(bleu).copyWith(borderRadius: BorderRadius.circular(40), border: Border.all(color: Colors.white, width: 4)), child: Text('GO', style: st(24))),
                              ]))))),
            ])),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          OutlinedButton.icon(
              onPressed: () {
                if (a.isAnimating) return;
                setState(() {
                  lot = tirage();
                  de = vers = 0;
                  a.reset();
                });
              },
              icon: const Icon(Icons.shuffle),
              label: Text(t('Mélanger', 'Shuffle'))),
          FilledButton.icon(onPressed: modifier, icon: const Icon(Icons.tune), label: Text(t('Personnaliser', 'Customise'))),
        ]),
      ]);
}

const palettes = <List<Color>>[
  [Color(0xFFFF3D9A), violet, Color(0xFF2F9BFF), vert, Color(0xFFFF8A1F), Color(0xFFFFC51F)],
  [cyan, bleu, violet, Color(0xFF0E9FB5), Color(0xFF3B5BFF), Color(0xFF9D5CFF)],
  [Color(0xFFFF5A36), ambre, Color(0xFFE11D48), Color(0xFFF97316), Color(0xFFFACC15), Color(0xFFDB2777)],
];
const nomsFr = ['Fête', 'Galaxie', 'Feu'];
const nomsEn = ['Party', 'Galaxy', 'Fire'];

class Disque extends CustomPainter {
  final List<String> lot;
  final List<Color> tons;
  Disque(this.lot, this.tons);
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2, s = 2 * pi / lot.length;
    final zone = Rect.fromCircle(center: Offset(r, r), radius: r);
    canvas.translate(r, r);
    for (var k = 0; k < lot.length; k++) {
      final c = tons[(k % tons.length == 0 && k == lot.length - 1) ? 1 : k % tons.length];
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
