import 'sons.dart';
import 'icones.dart';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'commun.dart';
import 'gages.dart';
import 'plus.dart';

const palettes = <List<Color>>[
  [cyan, Color(0xFF3B82F6), violet, rose, vert, ambre],
  [cyan, Color(0xFF38BDF8), Color(0xFF6366F1), Color(0xFF9D5CFF)],
  [Color(0xFFFF5A36), ambre, Color(0xFFE11D48), Color(0xFFFACC15)],
];
const nomsFr = ['Néon', 'Glace', 'Plasma'];
const nomsEn = ['Neon', 'Ice', 'Plasma'];
const _ecran = Color(0xFF060A1C);

/// Couleurs de la roue : palette choisie, sinon selon le thème (-1).
List<Color> tonsDe(String cat, int palette) {
  if (palette >= 0) return palettes[palette % palettes.length];
  const themes = <String, List<Color>>{
    'Amour': [Color(0xFFFF2D75), Color(0xFFFF7AB6), Color(0xFFB0124F), Color(0xFFD946EF)],
    'Ami': [Color(0xFF22D3EE), Color(0xFFFFB020), Color(0xFF14B86A), Color(0xFF3B82F6)],
    'Camarade': [Color(0xFF3B82F6), Color(0xFFFACC15), Color(0xFF38BDF8), Color(0xFF6366F1)],
    'Famille': [Color(0xFFFF8A1F), Color(0xFF14B86A), Color(0xFFFFB020), Color(0xFFE05D5D)],
    'Collègue': [Color(0xFF64748B), Color(0xFF38BDF8), Color(0xFF818CF8), Color(0xFF2DD4BF)],
    'Soirée': [Color(0xFF9D5CFF), Color(0xFFFF4FA3), Color(0xFF22D3EE), Color(0xFFFACC15)],
    'Burkina': [Color(0xFFEF2B2D), Color(0xFF009E49), Color(0xFFFCD116), Color(0xFF007A39)],
  };
  for (final e in themes.entries) {
    if (cat.contains(e.key)) return e.value;
  }
  return palettes[0];
}

/// Cases d'une roue : celles du thème, puis le répertoire commun pour atteindre [n].
/// Les roues de décision et les roues personnelles répètent leurs propres choix.
List<String> casesDe(String cat, int n, {bool melange = false}) {
  if (cat.startsWith('Nombre')) {
    final nombres = [for (var k = 1; k <= n; k++) '-|$k|$k'];
    if (melange) nombres.shuffle();
    return nombres;
  }
  final liste = [...gages[cat]!];
  final propre = cat.startsWith('⭐') || const ['Oui ou Non', 'Repas', 'Sortie', 'Sport', 'Qui commence'].any(cat.contains);
  if (!propre) {
    for (final e in plus.entries) {
      if (cat.split('|')[0].contains(e.key)) liste.addAll([for (final ligne in e.value.split('\n')) '-|$ligne']);
    }
  }
  if (melange) liste.shuffle();
  if (!propre && !cat.startsWith('Vérité') && liste.length < n) {
    final autres = [...reserve]..removeWhere(liste.contains);
    if (melange) autres.shuffle();
    liste.addAll(autres);
  }
  return [for (var k = 0; k < n; k++) liste[k % liste.length]];
}

class PageRoue extends StatefulWidget {
  const PageRoue({super.key});
  @override
  State<PageRoue> createState() => _R();
}

class _R extends State<PageRoue> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 5));
  String cat = gages.keys.first;
  int parts = memoire.getInt('cases') ?? 20;
  bool geante = memoire.getBool('geante2') ?? false;
  int palette = memoire.getInt('palette') ?? -1;
  late List<String> lot = tirage();
  final historique = <String>[];
  double de = 0, vers = 0;
  int dernier = 0;

  List<String> tirage() => casesDe(cat, parts, melange: true);
  List<String> debut() => casesDe(cat, parts);
  double get angle => de + (vers - de) * Curves.easeOutQuart.transform(a.value);
  int get vise => (((2 * pi - angle % (2 * pi)) % (2 * pi)) / (2 * pi / lot.length)).floor() % lot.length;
  String texte(String v) => v.split('|')[langue.value == 'fr' ? 1 : 2];
  List<Color> get tons => tonsDe(cat, palette);

  @override
  void initState() {
    super.initState();
    a.addListener(() {
      if (vise != dernier) { HapticFeedback.selectionClick(); jouerSon('tic'); }
      dernier = vise;
    });
  }

  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  void poser(List<String> nouveau) => setState(() {
        lot = nouveau;
        de = vers = 0;
        a.reset();
      });

  void changer(String c) {
    if (a.isAnimating) return;
    cat = c;
    poser(tirage());
  }

  void lancer() {
    if (a.isAnimating) return;
    de = vers % (2 * pi);
    vers = de + 16 * pi + Random().nextDouble() * 2 * pi;
    a.forward(from: 0).then((_) {
      if (mounted) resultat(lot[vise]);
    });
    setState(() {});
  }

  void resultat(String v) {
    { HapticFeedback.heavyImpact(); jouerSon('victoire'); }
    gagner(2);
    setState(() {
      historique.insert(0, texte(v));
      if (historique.length > 5) historique.removeLast();
    });
    showDialog(
        context: context,
        builder: (d) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    color: _ecran,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: cyan, width: 2),
                    boxShadow: [BoxShadow(color: cyan.withOpacity(0.4), blurRadius: 32)]),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(iconeDe(cat), color: cyan, size: 48),
                  const SizedBox(height: 8),
                  Text(l(cat).toUpperCase(), style: st(12, cyan).copyWith(letterSpacing: 3)),
                  const SizedBox(height: 16),
                  Text(texte(v), textAlign: TextAlign.center, style: st(24)),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(d);
                        lancer();
                      },
                      icon: const Icon(Icons.replay_rounded),
                      label: Text(t('Relancer', 'Spin again'))),
                  TextButton(
                      onPressed: () {
                        publier('Roue · ${texte(v)}');
                        Navigator.pop(d);
                      },
                      child: Text(t('Publier dans la communauté', 'Post to community'), style: st(13))),
                  if (lot.length > 2)
                    TextButton(
                        onPressed: () {
                          Navigator.pop(d);
                          poser([...lot]..remove(v));
                        },
                        child: Text(t('Retirer de la roue', 'Remove from wheel'), style: st(13, doux))),
                  TextButton(onPressed: () => Navigator.pop(d), child: Text(t('Fermer', 'Close'), style: st(13, doux))),
                ]))));
  }

  void ecrire(StateSetter maj, {String? ancien}) {
    final liste = gages[cat]!;
    saisir(context, t('Texte de la case', 'Slice text'), (s) {
      final x = s.replaceAll('|', ' ').replaceAll('\n', ' ');
      final v = '-|$x|$x';
      maj(() {
        final k = ancien == null ? -1 : liste.indexOf(ancien);
        if (k >= 0) {
          liste[k] = v;
        } else {
          liste.insert(0, v);
        }
      });
      garderGages();
    }, ancien == null ? '' : texte(ancien));
  }

  void nouvelleCategorie() => saisir(context, t('Nom de ta roue', 'Name of your wheel'), (s) {
        final nom = '⭐ ${couper(s.replaceAll('|', ' '), 20)}';
        gages.putIfAbsent(nom, () => ['-|Choix 1|Choice 1', '-|Choix 2|Choice 2']);
        garderGages();
        cat = nom;
        poser(debut());
      });

  void modifier() {
    if (a.isAnimating) return;
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (d) => StatefulBuilder(builder: (_, maj) {
              final liste = gages[cat] ?? <String>[];
              return SizedBox(
                  height: MediaQuery.of(context).size.height * 0.8,
                  child: ListView(padding: const EdgeInsets.all(12), children: [
                    Text(l(cat), style: st(20, clair)),
                    const SizedBox(height: 8),
                    Text('${t('Cases sur la roue', 'Wheel slices')} : $parts', style: st(13, doux)),
                    Slider(
                        min: 10,
                        max: 100,
                        divisions: 90,
                        value: parts.toDouble(),
                        onChanged: (v) {
                          maj(() => parts = v.round());
                          memoire.setInt('cases', parts);
                        }),
                    Wrap(spacing: 8, children: [
                      for (final n in const [20, 50, 75, 100])
                        ActionChip(
                            label: Text('$n'),
                            onPressed: () {
                              maj(() => parts = n);
                              memoire.setInt('cases', n);
                            }),
                    ]),
                    Wrap(spacing: 8, children: [
                      ChoiceChip(
                          label: Text(t('Selon le thème', 'By theme')),
                          selected: palette == -1,
                          onSelected: (_) {
                            maj(() => palette = -1);
                            memoire.setInt('palette', -1);
                          }),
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
                    ListTile(leading: Icon(Icons.add_circle, color: accent), title: Text(t('Ajouter une case', 'Add a slice')), onTap: () => ecrire(maj)),
                    ListTile(
                        leading: Icon(Icons.playlist_add_rounded, color: accent),
                        title: Text(t('Ajouter plusieurs cases (une par ligne)', 'Add several slices (one per line)')),
                        onTap: () => saisir(context, t('Une case par ligne', 'One slice per line'), (s) {
                              maj(() {
                                for (final ligne in s.split('\n')) {
                                  final x = ligne.replaceAll('|', ' ').trim();
                                  if (x.isNotEmpty) liste.insert(0, '-|$x|$x');
                                }
                              });
                              garderGages();
                            })),
                    for (final v in liste)
                      ListTile(
                          leading: const Icon(Icons.chevron_right_rounded),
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
                          label: Text(t('Réinitialiser cette roue', 'Reset this wheel')))
                    else
                      OutlinedButton.icon(
                          onPressed: () {
                            gages.remove(cat);
                            garderGages();
                            cat = gages.keys.first;
                            Navigator.pop(d);
                          },
                          icon: const Icon(Icons.delete_forever),
                          label: Text(t('Supprimer ma roue', 'Delete my wheel'))),
                    TextButton(
                        onPressed: () {
                          toutReinitialiser();
                          parts = 50;
                          palette = -1;
                          memoire.remove('cases');
                          memoire.remove('palette');
                          cat = gages.keys.first;
                          Navigator.pop(d);
                        },
                        child: Text(t('Tout réinitialiser', 'Reset everything'))),
                  ]));
            })).then((_) {
      if (!mounted) return;
      if (!gages.containsKey(cat)) cat = gages.keys.first;
      poser(debut());
    });
  }

  Widget tuileCategorie(String nom, IconData ic, bool choisi, VoidCallback f) => Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Presse(
          onTap: f,
          child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 86,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: choisi ? bleu : surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: choisi ? cyan : doux.withOpacity(0.3), width: choisi ? 2 : 1)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(ic, color: choisi ? Colors.white : accent),
                const SizedBox(height: 6),
                Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(10, choisi ? Colors.white : clair)),
              ]))));

  Widget roue() => LayoutBuilder(builder: (_, b) {
        final d = b.maxWidth * (geante ? 1.5 : 1.0);
        return SizedBox(
            height: geante ? d * 0.64 : d,
            child: ClipRect(
                child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minWidth: d,
                    maxWidth: d,
                    minHeight: d,
                    maxHeight: d,
                    child: FittedBox(
                        child: SizedBox(
                            width: 340,
                            height: 340,
                            child: Stack(alignment: Alignment.center, children: [
                              Transform.rotate(angle: angle, child: RepaintBoundary(child: CustomPaint(size: const Size(332, 332), painter: Disque([for (final v in lot) texte(v)], tons)))),
                              CustomPaint(size: const Size(340, 340), painter: Cadran(a.value)),
                              Container(
                                  width: 56,
                                  height: 56,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(shape: BoxShape.circle, color: _ecran, border: Border.all(color: cyan, width: 3), boxShadow: [BoxShadow(color: cyan.withOpacity(0.7), blurRadius: 24)]),
                                  child: Text('GO', style: st(20, cyan))),
                            ]))))));
      });

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(8, 6, 8, 20), children: [
        SizedBox(
            height: 74,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final c in gages.keys) tuileCategorie(l(c), iconeDe(c), c == cat, () => changer(c)),
              tuileCategorie(t('Créer', 'Create'), Icons.add_rounded, false, nouvelleCategorie),
            ])),
        const SizedBox(height: 8),
        Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: _ecran, borderRadius: BorderRadius.circular(30), border: Border.all(color: cyan.withOpacity(0.5)), boxShadow: [BoxShadow(color: cyan.withOpacity(0.2), blurRadius: 28)]),
            child: AnimatedBuilder(
                animation: a,
                builder: (_, __) => Column(children: [
                      Padding(
                          padding: const EdgeInsets.fromLTRB(14, 6, 4, 0),
                          child: Row(children: [
                            Expanded(child: Text('${l(cat).toUpperCase()}  //  ${lot.length}', style: st(12, cyan).copyWith(letterSpacing: 2))),
                            IconButton(
                                tooltip: geante ? t('Voir la roue entière', 'Show whole wheel') : t('Roue géante', 'Giant wheel'),
                                icon: Icon(geante ? Icons.zoom_out_map_rounded : Icons.zoom_in_rounded, color: cyan),
                                onPressed: () {
                                  setState(() => geante = !geante);
                                  memoire.setBool('geante2', geante);
                                }),
                          ])),
                      SizedBox(height: 52, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Center(child: Text(texte(lot[vise]), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: st(18))))),
                      const Icon(Icons.arrow_drop_down_rounded, color: rose, size: 44),
                      Presse(onTap: () { jouerSon('rejoue'); lancer(); }, child: roue()),
                    ]))),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          OutlinedButton.icon(
              onPressed: () {
                if (!a.isAnimating) poser(tirage());
              },
              icon: const Icon(Icons.shuffle),
              label: Text(t('Mélanger', 'Shuffle'))),
          FilledButton.icon(onPressed: modifier, icon: const Icon(Icons.tune), label: Text(t('Personnaliser', 'Customise'))),
        ]),
        if (historique.isNotEmpty) titre(t('Derniers résultats', 'Latest results')),
        for (final h in historique)
          Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Icon(Icons.history_rounded, size: 18, color: doux),
                const SizedBox(width: 8),
                Expanded(child: Text(h, style: TextStyle(color: clair))),
              ])),
      ]);
}

class Disque extends CustomPainter {
  final List<String> noms;
  final List<Color> tons;
  Disque(this.noms, this.tons);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2, s = 2 * pi / noms.length;
    final zone = Rect.fromCircle(center: Offset.zero, radius: r);
    canvas.translate(r, r);
    for (var k = 0; k < noms.length; k++) {
      var i = k % tons.length;
      if (i == 0 && k == noms.length - 1) i = 1;
      final c = tons[i], debut = -pi / 2 + k * s;
      canvas.drawArc(zone, debut, s, true, Paint()..color = Color.lerp(_ecran, c, k.isEven ? 0.42 : 0.24)!);
      canvas.drawArc(zone, debut, s, true, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = c.withOpacity(0.8));
      canvas.drawArc(zone.deflate(4), debut + s * 0.08, s * 0.84, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 6..color = c);
      // taille du texte adaptée au nombre de cases
      final arc = 2 * pi * r * 0.66 / noms.length;
      final taille = (arc * 0.72).clamp(4.6, 12.0).toDouble();
      final p = TextPainter(
          text: TextSpan(text: noms[k], style: TextStyle(color: Colors.white, fontSize: taille, fontWeight: FontWeight.w700, height: 1.05)),
          textDirection: TextDirection.ltr,
          maxLines: arc > taille * 2.3 ? 2 : 1,
          ellipsis: '…')
        ..layout(maxWidth: r * 0.66);
      canvas.save();
      canvas.rotate(debut + s / 2);
      p.paint(canvas, Offset(r * 0.28, -p.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(Disque old) => !listEquals(old.noms, noms) || old.tons != tons;
}

class Cadran extends CustomPainter {
  final double avance;
  Cadran(this.avance);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2, c = Offset(r, r);
    for (var k = 0; k < 72; k++) {
      final x = k * pi / 36, long = k % 6 == 0;
      final d = Offset(cos(x), sin(x));
      canvas.drawLine(c + d * (r - (long ? 13 : 9)), c + d * (r - 3),
          Paint()..strokeWidth = long ? 2.5 : 1..color = long ? cyan : cyan.withOpacity(0.35));
    }
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = rose;
    final zone = Rect.fromCircle(center: c, radius: r - 1);
    final tour = avance * 12 * pi;
    canvas.drawArc(zone, tour, 0.8, false, arc);
    canvas.drawArc(zone, tour + pi, 0.8, false, arc);
  }

  @override
  bool shouldRepaint(Cadran old) => old.avance != avance;
}
