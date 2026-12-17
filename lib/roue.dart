import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'commun.dart';
import 'gages.dart';
import 'salle.dart';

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

bool _decision(String cat) => const ['Vérité', 'Oui ou Non', 'Repas', 'Sortie', 'Nombre', 'Qui commence', 'Action', 'Sport'].any(cat.contains);

/// Cases disponibles : celles de la roue, complétées par le grand répertoire pour les gages.
List<String> casesDe(String cat, int n, {bool melange = false}) {
  if (cat.startsWith('Nombre')) {
    final nombres = [for (var k = 1; k <= 50; k++) '-|$k|$k'];
    if (melange) nombres.shuffle();
    return nombres.take(n).toList();
  }
  final base = [...gages[cat]!];
  if (melange) base.shuffle();
  if (base.length < n && !_decision(cat)) {
    final plus = [...reserve]..removeWhere(base.contains);
    if (melange) plus.shuffle();
    base.addAll(plus);
  }
  return base.take(n).toList();
}

IconData iconeDe(String cat) {
  const m = {
    'Ami': Icons.handshake_rounded,
    'Camarade': Icons.school_rounded,
    'Famille': Icons.home_rounded,
    'Amour': Icons.favorite_rounded,
    'Collègue': Icons.work_rounded,
    'garçons': Icons.sports_soccer_rounded,
    'filles': Icons.auto_awesome_rounded,
    'mélangés': Icons.groups_rounded,
    'Soirée': Icons.nightlife_rounded,
    'Burkina': Icons.public_rounded,
    'Vérité': Icons.psychology_rounded,
    'Action': Icons.flash_on_rounded,
    'Oui': Icons.help_rounded,
    'Repas': Icons.restaurant_rounded,
    'Sortie': Icons.explore_rounded,
    'Sport': Icons.fitness_center_rounded,
    'Nombre': Icons.pin_rounded,
    'Qui': Icons.person_search_rounded,
  };
  for (final e in m.entries) {
    if (cat.split('|')[0].contains(e.key)) return e.value;
  }
  return Icons.tune_rounded;
}

class PageRoue extends StatefulWidget {
  const PageRoue({super.key});
  @override
  State<PageRoue> createState() => _R();
}

class _R extends State<PageRoue> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 5));
  String cat = gages.keys.first;
  int parts = memoire.getInt('parts') ?? 12;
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
      if (vise != dernier) HapticFeedback.selectionClick();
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
    HapticFeedback.heavyImpact();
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
                        min: 4,
                        max: 50,
                        divisions: 46,
                        value: parts.toDouble(),
                        onChanged: (v) {
                          maj(() => parts = v.round());
                          memoire.setInt('parts', parts);
                        }),
                    Wrap(spacing: 8, children: [
                      for (final n in const [8, 12, 24, 50])
                        ActionChip(
                            label: Text('$n'),
                            onPressed: () {
                              maj(() => parts = n);
                              memoire.setInt('parts', n);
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
                          parts = 12;
                          palette = -1;
                          memoire.remove('parts');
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

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(10), children: [
        entete(),
        Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton.icon(
                onPressed: () => aller(context, const PageSalle()),
                icon: const Icon(Icons.groups_rounded),
                label: Text(t('Jouer à plusieurs (local ou en ligne)', 'Play together (local or online)')))),
        SizedBox(
            height: 78,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final c in gages.keys) tuileCategorie(l(c), iconeDe(c), c == cat, () => changer(c)),
              tuileCategorie(t('Créer', 'Create'), Icons.add_rounded, false, nouvelleCategorie),
            ])),
        const SizedBox(height: 14),
        Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                color: _ecran,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: cyan.withOpacity(0.5)),
                boxShadow: [BoxShadow(color: cyan.withOpacity(0.2), blurRadius: 28)]),
            child: Column(children: [
              Text('${l(cat).toUpperCase()}  //  ${lot.length}', style: st(12, cyan).copyWith(letterSpacing: 3)),
              const SizedBox(height: 6),
              const Icon(Icons.keyboard_double_arrow_down_rounded, color: rose, size: 30),
              Presse(
                  onTap: lancer,
                  child: AnimatedBuilder(
                      animation: a,
                      builder: (_, __) => AspectRatio(
                          aspectRatio: 1,
                          child: FittedBox(
                              child: SizedBox(
                                  width: 360,
                                  height: 360,
                                  child: Stack(alignment: Alignment.center, children: [
                                    Transform.rotate(angle: angle, child: CustomPaint(size: const Size(330, 330), painter: Disque([for (final v in lot) texte(v)], tons))),
                                    CustomPaint(size: const Size(360, 360), painter: Cadran(a.value)),
                                    Container(
                                        width: 64,
                                        height: 64,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: _ecran,
                                            border: Border.all(color: cyan, width: 3),
                                            boxShadow: [BoxShadow(color: cyan.withOpacity(0.7), blurRadius: 24)]),
                                        child: Text('GO', style: st(22, cyan))),
                                  ])))))),
            ])),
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
      canvas.drawArc(zone.deflate(4), debut + 0.02, s - 0.04, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 6..color = c);
      final p = TextPainter(
          text: TextSpan(text: noms[k], style: TextStyle(color: Colors.white, fontSize: noms.length <= 12 ? 11 : noms.length <= 20 ? 9.5 : noms.length <= 32 ? 7.8 : 6.4, fontWeight: FontWeight.w700, height: 1.05)),
          textDirection: TextDirection.ltr,
          maxLines: noms.length <= 8 ? 3 : noms.length <= 16 ? 2 : 1,
          ellipsis: '…')
        ..layout(maxWidth: r * 0.64);
      canvas.save();
      canvas.rotate(debut + s / 2);
      p.paint(canvas, Offset(r * 0.30, -p.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(Disque old) => true;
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
