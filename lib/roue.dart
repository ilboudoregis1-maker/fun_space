import 'fond_frais.dart';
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
const _ecran = Color(0xFFEFF3FF);

/// Couleurs de la roue : palette choisie, sinon selon le thème (-1).
List<Color> tonsDe(String cat, int palette) {
  if (palette >= 0) return palettes[palette % palettes.length];
  const themes = <String, List<Color>>{
    'Amour': [Color(0xFFFF2D75), Color(0xFFFF7AB6), Color(0xFFB0124F), Color(0xFFD946EF)],
    'Ami': [Color(0xFF22D3EE), Color(0xFFFFB020), Color(0xFF14B86A), Color(0xFF3B82F6)],
    'Camarade': [Color(0xFF3B82F6), Color(0xFFFACC15), Color(0xFF38BDF8), Color(0xFF6366F1)],
    'Famille': [Color(0xFFFF8A1F), Color(0xFF14B86A), Color(0xFFFFB020), Color(0xFFE05D5D)],
    'Collègue': [Color(0xFF64748B), Color(0xFF38BDF8), Color(0xFF818CF8), Color(0xFF2DD4BF)],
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
  final String? depart;
  const PageRoue({super.key, this.depart});
  @override
  State<PageRoue> createState() => _R();
}

class _R extends State<PageRoue> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 5));
  late String cat = widget.depart ?? gages.keys.first;
  int parts = memoire.getInt('cases') ?? 20;
  bool geante = memoire.getBool('geante2') ?? false;
  int palette = memoire.getInt('palette') ?? -1;
  late List<String> lot = tirage();
  final historique = <String>[];
  double de = 0, vers = 0;
  int dernier = 0;

  List<String> tirage() => _noms(casesDe(cat, parts, melange: true));
  List<String> debut() => _noms(casesDe(cat, parts));
  double get angle => de + (vers - de) * Curves.easeOutQuart.transform(a.value);
  int get vise => (((2 * pi - angle % (2 * pi)) % (2 * pi)) / (2 * pi / lot.length)).floor() % lot.length;
  String texte(String v) => v.split('|')[langue.value == 'fr' ? 1 : 2];
  List<Color> get tons => tonsDe(cat, palette);

  @override
  void initState() {
    super.initState();
    gages.putIfAbsent('Groupe', () => [
          '-|Dis à {nom} de te faire un compliment|Tell {nom} to compliment you',
          '-|Dis à {nom} d’imiter un animal|Tell {nom} to imitate an animal',
          '-|Dis à {nom} de chanter un refrain|Tell {nom} to sing a chorus',
          '-|Dis à {nom} de faire 10 pompes|Tell {nom} to do 10 push-ups',
          '-|Dis à {nom} de danser 15 secondes|Tell {nom} to dance for 15 seconds',
          '-|Dis à {nom} de raconter sa plus grosse honte|Tell {nom} to share an embarrassing story',
          '-|Dis à {nom} de te faire rire|Tell {nom} to make you laugh',
          '-|Dis à {nom} d’imiter un autre joueur|Tell {nom} to imitate another player',
          '-|Dis à {nom} de te donner un surnom|Tell {nom} to give you a nickname',
          '-|Dis à {nom} de faire un discours de 20 secondes|Tell {nom} to give a 20 s speech',
          '-|Dis à {nom} de mimer un métier|Tell {nom} to mime a job',
          '-|Dis à {nom} de t’offrir un cadeau imaginaire|Tell {nom} to give you an imaginary gift',
          '-|Dis à {nom} de parler comme un robot 30 s|Tell {nom} to talk like a robot for 30 s',
          '-|Dis à {nom} de choisir qui joue ensuite|Tell {nom} to pick who plays next',
        ]);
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

  List<String> get joueurs => memoire.getStringList('joueurs') ?? [pseudo.value];
  int tourJ = 0;
  final _hasard = Random();
  String get actif => joueurs.isEmpty ? '' : joueurs[tourJ % joueurs.length];

  String _cible() {
    final autres = [...joueurs]..remove(actif);
    if (autres.isEmpty) return actif;
    return autres[_hasard.nextInt(autres.length)];
  }

  List<String> _noms(List<String> l) => [for (final v in l) v.contains('{nom}') ? v.replaceAll('{nom}', _cible()) : v];

  Widget panneauJoueurs() {
    final js = joueurs;
    return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: _ecran, borderRadius: BorderRadius.circular(24), border: Border.all(color: rose.withOpacity(0.6), width: 1.5), boxShadow: [BoxShadow(color: rose.withOpacity(0.25), blurRadius: 20)]),
        child: Column(children: [
          Row(children: [
            Pouls(
                child: Container(
                    width: 54,
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFFE11D72)]), border: Border.all(color: Colors.white, width: 2), boxShadow: [BoxShadow(color: rose, blurRadius: 16)]),
                    child: Text(actif.isEmpty ? '?' : actif[0].toUpperCase(), style: st(24)))),
            const SizedBox(width: 12),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(js.length < 2 ? t('AJOUTE AU MOINS 2 JOUEURS', 'ADD AT LEAST 2 PLAYERS') : t('AU TOUR DE', 'TURN OF'), style: st(11, cyan).copyWith(letterSpacing: 3)),
              AnimatedSwitcher(duration: const Duration(milliseconds: 400), transitionBuilder: (c, an) => ScaleTransition(scale: an, child: c), child: Text(actif, key: ValueKey(actif + '$tourJ'), style: st(26))),
            ])),
            IconButton(
                tooltip: t('Ajouter un joueur', 'Add a player'),
                icon: Icon(Icons.person_add_rounded, color: cyan),
                onPressed: () => saisir(context, t('Prénom du joueur', 'Player name'), (x) {
                      memoire.setStringList('joueurs', [...joueurs, x]);
                      setState(() {});
                    })),
          ]),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (var i = 0; i < js.length; i++)
              InputChip(
                  label: Text(js[i]),
                  backgroundColor: i == tourJ % js.length ? rose.withOpacity(0.4) : null,
                  onDeleted: js.length > 1
                      ? () {
                          memoire.setStringList('joueurs', [...js]..removeAt(i));
                          setState(() {});
                        }
                      : null),
          ]),
        ]));
  }

  void _dialogJoueurs(String v) {
    final nom = actif;
    final txt = texte(v);
    final cible = joueurs.firstWhere((j) => j != nom && txt.contains(j), orElse: () => '');
    final qui = cible.isEmpty ? nom : cible;
    int? rep;
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (d) => StatefulBuilder(builder: (ctx, maj) {
              final oui = rep == 1;
              final coul = rep == null ? cyan : (oui ? const Color(0xFF14B86A) : const Color(0xFFE5484D));
              return Dialog(
                  backgroundColor: Colors.transparent,
                  child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(color: _ecran, borderRadius: BorderRadius.circular(30), border: Border.all(color: coul, width: 2.5), boxShadow: [BoxShadow(color: coul.withOpacity(0.55), blurRadius: 36)]),
                      child: SingleChildScrollView(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Pouls(
                            child: Container(
                                width: 76,
                                height: 76,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFFE11D72)]), border: Border.all(color: Colors.white, width: 3), boxShadow: [BoxShadow(color: coul, blurRadius: 22)]),
                                child: Text(nom.isEmpty ? '?' : nom[0].toUpperCase(), style: st(34)))),
                        const SizedBox(height: 8),
                        Text('${t('TOUR DE', 'TURN OF')} ${nom.toUpperCase()}', style: st(13, cyan).copyWith(letterSpacing: 3)),
                        const SizedBox(height: 14),
                        Apparait(Text(txt, textAlign: TextAlign.center, style: st(txt.length > 50 ? 22 : 27))),
                        const SizedBox(height: 18),
                        if (rep == null) ...[
                          Text(t('$qui le fait ?', 'Does $qui do it?'), textAlign: TextAlign.center, style: st(20, ambre)),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(
                                child: FilledButton(
                                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF14B86A), padding: const EdgeInsets.symmetric(vertical: 22)),
                                    onPressed: () {
                                      jouerSon('bonus');
                                      maj(() => rep = 1);
                                    },
                                    child: Text('✅ ${t('OUI', 'YES')}', style: st(22)))),
                            const SizedBox(width: 10),
                            Expanded(
                                child: FilledButton(
                                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE5484D), padding: const EdgeInsets.symmetric(vertical: 22)),
                                    onPressed: () {
                                      jouerSon('piege');
                                      maj(() => rep = 0);
                                    },
                                    child: Text('❌ ${t('NON', 'NO')}', style: st(22)))),
                          ]),
                        ] else ...[
                          TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 700),
                              curve: Curves.elasticOut,
                              builder: (_, sc, c) => Transform.scale(scale: sc, child: c),
                              child: Text(oui ? '✅ $qui ${t('le fait !', 'does it!')}' : '❌ ${t('Rien : $qui ne fait rien', 'Nothing: $qui does nothing')}', textAlign: TextAlign.center, style: st(23))),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                              onPressed: () {
                                Navigator.pop(d);
                                tourJ++;
                                poser(tirage());
                              },
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: Text(t('Joueur suivant', 'Next player'))),
                        ],
                      ]))));
            }));
  }

  void resultat(String v) {
    { HapticFeedback.heavyImpact(); jouerSon('victoire'); }
    gagner(2);
    setState(() {
      historique.insert(0, texte(v));
      if (historique.length > 5) historique.removeLast();
    });
    if (joueurs.length >= 2) {
      _dialogJoueurs(v);
      return;
    }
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
        panneauJoueurs(),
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
          text: TextSpan(text: noms[k], style: TextStyle(color: const Color(0xFF0B1437), fontSize: taille, fontWeight: FontWeight.w700, height: 1.05)),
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


class Pouls extends StatefulWidget {
  final Widget child;
  const Pouls({super.key, required this.child});
  @override
  State<Pouls> createState() => _PoulsE();
}

class _PoulsE extends State<Pouls> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: c, child: widget.child, builder: (_, ch) => Transform.scale(scale: 1 + 0.09 * Curves.easeInOut.transform(c.value), child: ch));
}

class PageRoueChoix extends StatelessWidget {
  const PageRoueChoix({super.key});

  Widget carte(BuildContext context, String c, int k) {
    final col = tonsDe(c, -1).first;
    return Apparait(
        delai: 70 * k,
        Presse(
            onTap: () => aller(context, Scaffold(appBar: AppBar(title: Text(l(c))), body: SafeArea(child: PageRoue(depart: c)))),
            child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [col, Color.lerp(col, Colors.black, 0.4)!]),
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [BoxShadow(color: col.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Flotte(Icon(iconeDe(c), color: Colors.white, size: 44)),
                  const Spacer(),
                  Text(l(c), maxLines: 2, style: st(17, Colors.white)),
                ]))));
  }

  @override
  Widget build(BuildContext context) {
    final cles = gages.keys.toList();
    return Stack(children: [
      Positioned.fill(child: FondFrais.simple(const [violet, cyan])),
      ListView(padding: const EdgeInsets.all(16), children: [
        Apparait(Text(t('Choisis une roue', 'Pick a wheel'), style: st(24, clair))),
        const SizedBox(height: 4),
        Apparait(delai: 80, Text(t('Touche une catégorie pour ouvrir la roue', 'Tap a category to open the wheel'), style: TextStyle(color: doux))),
        const SizedBox(height: 16),
        GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.05,
            children: [for (var k = 0; k < cles.length; k++) carte(context, cles[k], k)]),
      ]),
    ]);
  }
}
