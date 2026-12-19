import 'sons.dart';
import 'dart:async' as da;
import 'dart:math' as mt;
import 'package:flutter/services.dart' as sv;
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'commun.dart';
import 'gages.dart';
import 'roue.dart';
import 'prefere.dart';
import 'salle.dart';
import 'jeux_duo.dart';
import 'fond_frais.dart';

const _palettesJeux = <List<Color>>[
  [Color(0xFF14B86A), Color(0xFF3B82F6), Color(0xFF9D5CFF)],
  [Color(0xFFF0309A), Color(0xFFFF8A1F), Color(0xFF7B2FFF)],
];

String _codeSalle() {
  const l = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final r = Random.secure();
  return List.generate(5, (_) => l[r.nextInt(l.length)]).join();
}

/// Onglet Jeux : la roue est affichée par défaut, les autres jeux sont à côté.
class PageJeux extends StatefulWidget {
  const PageJeux({super.key});
  @override
  State<PageJeux> createState() => _Jx();
}

class _Jx extends State<PageJeux> {
  void rejoindreSalle() => saisir(context, t('Code de la salle', 'Room code'), (s) {
        final c = s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
        if (c.length == 5) {
          aller(context, PagePartie(code: c));
        } else {
          message(t('Le code fait 5 caractères', 'The code has 5 characters'));
        }
      });

  void ouvrir(int k, String nom) {
    if (k == 5) {
      lancerLocal(k, nom);
      return;
    }
    showModalBottomSheet(
        context: context,
        builder: (c) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(nom, textAlign: TextAlign.center, style: st(20, clair)),
                  const SizedBox(height: 4),
                  Text(t('Comment veux-tu jouer ?', 'How do you want to play?'), textAlign: TextAlign.center, style: TextStyle(color: doux)),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(c);
                        lancerLocal(k, nom);
                      },
                      icon: const Icon(Icons.phone_android_rounded),
                      label: Text(t('Sur ce téléphone', 'On this phone'))),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(c);
                        aller(context, PagePartie(code: _codeSalle()));
                      },
                      icon: const Icon(Icons.public_rounded),
                      label: Text(t('Créer une salle en ligne', 'Create an online room'))),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(c);
                        rejoindreSalle();
                      },
                      icon: const Icon(Icons.login_rounded),
                      label: Text(t('Rejoindre avec un code', 'Join with a code'))),
                ]))));
  }

  void lancerLocal(int k, String nom) {
    if (k == 4) {
      aller(context, const PagePrefere());
    } else if (k == 5) {
      aller(context, const PageSalle());
    } else {
      const jeux = [PageRoue(), JeuVerite(), JeuMorpion(), JeuMemoire()];
      aller(context, Scaffold(appBar: AppBar(title: Text(nom)), body: SafeArea(child: SizedBox.expand(child: jeux[k]))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final noms = [t('La roue', 'Wheel'), t('Vérité / Action', 'Truth / Dare'), t('Morpion', 'Tic-tac-toe'), 'Memory', t('Tu préfères ?', 'Would you rather?'), t('À plusieurs', 'Multiplayer')];
    const icones = [Icons.casino_rounded, Icons.theater_comedy_rounded, Icons.grid_3x3_rounded, Icons.style_rounded, Icons.compare_arrows_rounded, Icons.groups_rounded];
    const teintes = [Color(0xFF14B86A), Color(0xFFF0309A), Color(0xFF3B82F6), Color(0xFF9D5CFF), Color(0xFFD9690F), Color(0xFF7B2FFF)];
    return Stack(children: [
      Positioned.fill(child: FondFrais(palettes: _palettesJeux)),
      GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(16),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 0.95,
      children: [
        for (var k = 0; k < noms.length; k++)
          Apparait(delai: 70 * k, Presse(
              onTap: () => ouvrir(k, noms[k]),
              child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [teintes[k], Color.lerp(teintes[k], Colors.black, 0.3)!]),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [BoxShadow(color: teintes[k].withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 6))]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Flotte(Icon(icones[k], color: Colors.white, size: 48)),
                    const Spacer(),
                    Text(noms[k], maxLines: 2, style: st(17, Colors.white)),
                  ])))),
      ],
    )]);
  }
}

class JeuMorpion extends StatefulWidget {
  const JeuMorpion({super.key});
  @override
  State<JeuMorpion> createState() => _Mo();
}

class _Mo extends State<JeuMorpion> {
  static const lignes = [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]];
  List<String> c = List.filled(9, '');
  String tour = 'X';
  bool contreTel = true;
  int scoreX = 0, scoreO = 0, partie = 0;

  String get gagnant {
    for (final l in lignes) {
      if (c[l[0]] != '' && c[l[0]] == c[l[1]] && c[l[1]] == c[l[2]]) return c[l[0]];
    }
    return '';
  }

  bool get fini => gagnant != '' || !c.contains('');

  void poser(int k, String signe) {
    c[k] = signe;
    tour = signe == 'X' ? 'O' : 'X';
    final g = gagnant;
    if (g == 'X') {
      scoreX++;
      gagner(5);
    } else if (g == 'O') {
      scoreO++;
    }
    if (g != '') { HapticFeedback.heavyImpact(); jouerSon('victoire'); }
  }

  void toucher(int k) {
    if (c[k] != '' || fini || (contreTel && tour == 'O')) return;
    setState(() => poser(k, tour));
    if (contreTel && !fini) {
      final manche = partie;
      Timer(const Duration(milliseconds: 450), () {
        if (mounted && manche == partie && !fini && tour == 'O') setState(() => poser(choixTel(), 'O'));
      });
    }
  }

  int choixTel() {
    final libres = [for (var k = 0; k < 9; k++) if (c[k] == '') k];
    for (final signe in ['O', 'X']) {
      for (final l in lignes) {
        final vides = l.where((k) => c[k] == '').toList();
        if (vides.length == 1 && l.where((k) => c[k] == signe).length == 2) return vides.first;
      }
    }
    if (c[4] == '' && Random().nextBool()) return 4;
    return libres[Random().nextInt(libres.length)];
  }

  void rejouer() => setState(() {
        c = List.filled(9, '');
        tour = 'X';
        partie++;
      });

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        SegmentedButton<bool>(
            segments: [ButtonSegment(value: true, label: Text(t('Contre le téléphone', 'Versus phone'))), ButtonSegment(value: false, label: Text(t('À deux', 'Two players')))],
            selected: {contreTel},
            onSelectionChanged: (s) {
              contreTel = s.first;
              scoreX = scoreO = 0;
              rejouer();
            }),
        const SizedBox(height: 12),
        Text('X  $scoreX   —   $scoreO  O', textAlign: TextAlign.center, style: st(24, clair)),
        const SizedBox(height: 6),
        Text(gagnant != '' ? '${t('Victoire de', 'Winner:')} $gagnant 🎉' : fini ? t('Match nul', 'Draw') : '${t('Au tour de', 'Turn of')} $tour', textAlign: TextAlign.center, style: st(16, accent)),
        const SizedBox(height: 12),
        GridView.count(crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 10, crossAxisSpacing: 10, children: [
          for (var k = 0; k < 9; k++)
            Presse(
                onTap: () => toucher(k),
                child: Container(
                    alignment: Alignment.center,
                    decoration: verre(c[k] == 'X' ? cyan : c[k] == 'O' ? rose : null),
                    child: Text(c[k], style: st(54, c[k] == 'X' ? cyan : rose)))),
        ]),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: rejouer, icon: const Icon(Icons.replay_rounded), label: Text(t('Nouvelle manche', 'New round'))),
      ]);
}

const _vIcons = [Icons.rocket_launch_rounded, Icons.bolt_rounded, Icons.favorite_rounded, Icons.star_rounded, Icons.diamond_rounded, Icons.music_note_rounded, Icons.pets_rounded, Icons.local_fire_department_rounded, Icons.cake_rounded, Icons.sports_soccer_rounded, Icons.emoji_events_rounded, Icons.ac_unit_rounded, Icons.wb_sunny_rounded, Icons.nightlight_round, Icons.public_rounded, Icons.auto_awesome_rounded];
const _vCols = [Color(0xFF22D3EE), Color(0xFFFACC15), Color(0xFFFF4FA3), Color(0xFFFFB020), Color(0xFF38BDF8), Color(0xFF9D5CFF), Color(0xFF14B86A), Color(0xFFFF6B35), Color(0xFFF472B6), Color(0xFF4ADE80), Color(0xFFFACC15), Color(0xFF7DD3FC), Color(0xFFFFB020), Color(0xFFA78BFA), Color(0xFF34D399), Color(0xFFE879F9)];

class JeuMemoire extends StatefulWidget {
  const JeuMemoire({super.key});
  @override
  State<JeuMemoire> createState() => _Me();
}

class _Me extends State<JeuMemoire> {
  static const _symb = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12', '13', '14', '15'];
  int niveau = 1, coups = 0, trouvees = 0;
  List<String> cartes = [];
  List<bool> visibles = [], faites = [];
  int? premiere;
  bool bloque = true;
  bool montre = true;
  da.Timer? _timer;

  int get paires => mt.min(10, 2 + (niveau - 1) ~/ 4);
  int get duree => mt.max(1500 + paires * 250, 1500 + paires * 500 - niveau * 8);
  int get sauve => int.tryParse((memoire.getStringList('mem_max') ?? ['1']).first) ?? 1;

  @override
  void initState() {
    super.initState();
    niveau = sauve.clamp(1, 100);
    demarrer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void demarrer() {
    _timer?.cancel();
    final p = paires;
    final s = [..._symb]..shuffle(mt.Random());
    cartes = [...s.take(p), ...s.take(p)]..shuffle(mt.Random());
    faites = List.filled(cartes.length, false);
    visibles = List.filled(cartes.length, true);
    premiere = null;
    coups = 0;
    trouvees = 0;
    montre = true;
    bloque = true;
    setState(() {});
    _timer = da.Timer(Duration(milliseconds: duree), cacher);
  }

  void cacher() {
    _timer?.cancel();
    if (!mounted) return;
    setState(() {
      visibles = List.filled(cartes.length, false);
      montre = false;
      bloque = false;
    });
  }

  void toucher(int i) {
    if (bloque || visibles[i] || faites[i]) return;
    sv.HapticFeedback.selectionClick();
    jouerSon('pas');
    setState(() => visibles[i] = true);
    if (premiere == null) {
      premiere = i;
      return;
    }
    final a = premiere!;
    premiere = null;
    coups++;
    if (cartes[a] == cartes[i]) {
      sv.HapticFeedback.mediumImpact();
      jouerSon('gagne');
      setState(() {
        faites[a] = true;
        faites[i] = true;
        trouvees++;
      });
      if (trouvees == paires) gagne();
    } else {
      bloque = true;
      da.Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() {
          visibles[a] = false;
          visibles[i] = false;
          bloque = false;
        });
      });
    }
  }

  void gagne() {
    jouerSon('victoire');
    final et = coups <= paires + paires ~/ 2 ? 3 : (coups <= paires * 2 ? 2 : 1);
    if (niveau >= sauve && niveau < 100) memoire.setStringList('mem_max', ['${niveau + 1}']);
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (d) => AlertDialog(
              title: Text(niveau == 100 ? '🏆 100 niveaux terminés !' : 'Bravo ! ${'⭐' * et}'),
              content: Text('Niveau $niveau terminé en $coups coups.'),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(d);
                      demarrer();
                    },
                    child: const Text('Rejouer')),
                if (niveau < 100)
                  FilledButton(
                      onPressed: () {
                        Navigator.pop(d);
                        niveau++;
                        demarrer();
                      },
                      child: const Text('Niveau suivant')),
              ],
            ));
  }

  void choisirNiveau() => showModalBottomSheet(
      context: context,
      builder: (c) => GridView.count(
          padding: const EdgeInsets.all(16),
          crossAxisCount: 5,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (var n = 1; n <= 100; n++)
              FilledButton(
                  style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: n > sauve
                      ? null
                      : () {
                          Navigator.pop(c);
                          niveau = n;
                          demarrer();
                        },
                  child: Text('$n')),
          ]));

  Widget carte(int i, double w, double h) {
    final vue = visibles[i] || faites[i];
    final fait = faites[i];
    final taille = (w < h ? w : h) * 0.5;
    final k = int.tryParse(cartes[i]) ?? 0;
    final coul = _vCols[k % 16];
    Widget face(bool devant) => Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: devant ? (fait ? const [Color(0xFF14B86A), Color(0xFF0B7A45)] : const [Color(0xFF111A44), Color(0xFF0A0F2C)]) : const [Color(0xFF7B2FFF), Color(0xFFE11D72)]),
            border: Border.all(color: devant ? coul : Colors.white38, width: devant ? 3 : 2),
            boxShadow: [BoxShadow(color: (devant ? coul : const Color(0xFF7B2FFF)).withOpacity(0.55), blurRadius: devant ? 22 : 12)]),
        child: devant
            ? Stack(alignment: Alignment.center, children: [
                Icon(_vIcons[k % 16], size: taille, color: fait ? Colors.white : coul, shadows: [Shadow(color: coul, blurRadius: 24)]),
                if (fait) const Positioned(top: 6, right: 6, child: Icon(Icons.check_circle_rounded, color: Colors.white, size: 22)),
              ])
            : Center(child: Icon(Icons.bolt_rounded, size: taille * 0.8, color: Colors.white70)));
    return GestureDetector(
        onTap: () => toucher(i),
        child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: vue ? 1.0 : 0.0),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            builder: (_, v, __) {
              final ang = v * mt.pi;
              final devant = ang > mt.pi / 2;
              return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..setEntry(3, 2, 0.0012)..rotateY(ang),
                  child: devant ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(mt.pi), child: face(true)) : face(false));
            }));
  }

  Widget corps(BuildContext context) {
    final n = cartes.length;
    final col = n <= 4 ? 2 : (n <= 12 ? 3 : 4);
    final c0 = Theme.of(context).colorScheme.onSurface;
    return Column(children: [
      Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
          child: Row(children: [
            Expanded(child: Text('Niveau $niveau / 100', style: TextStyle(color: c0, fontSize: 20, fontWeight: FontWeight.bold))),
            Text('Coups : $coups', style: TextStyle(color: c0)),
            IconButton(icon: Icon(Icons.grid_view_rounded, color: c0), onPressed: choisirNiveau),
            IconButton(icon: Icon(Icons.refresh_rounded, color: c0), onPressed: demarrer),
          ])),
      if (montre)
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(children: [
              Text('Mémorise toutes les cartes !', style: TextStyle(color: c0, fontSize: 16)),
              const SizedBox(height: 6),
              TweenAnimationBuilder<double>(
                  key: ValueKey('$niveau$coups${cartes.hashCode}'),
                  tween: Tween(begin: 1, end: 0),
                  duration: Duration(milliseconds: duree),
                  builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 8, borderRadius: BorderRadius.circular(8))),
              TextButton(onPressed: cacher, child: const Text('Je suis prêt')),
            ]))
      else
        Padding(padding: const EdgeInsets.only(top: 6), child: Text('Retrouve les paires', style: TextStyle(color: c0, fontSize: 16))),
      Expanded(
          child: Padding(
              padding: const EdgeInsets.all(12),
              child: LayoutBuilder(builder: (c, b) {
                const gap = 10.0;
                final rows = (n / col).ceil();
                final w = (b.maxWidth - gap * (col - 1)) / col;
                final h = ((b.maxHeight - gap * (rows - 1)) / rows).clamp(70.0, 400.0);
                return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: col, mainAxisSpacing: gap, crossAxisSpacing: gap, childAspectRatio: w / h),
                    itemCount: n,
                    itemBuilder: (_, i) => carte(i, w, h));
              }))),
    ]);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (c, b) => SizedBox(height: b.maxHeight.isFinite ? b.maxHeight : MediaQuery.of(context).size.height - 160, child: corps(context)));
}

class JeuMains extends StatefulWidget {
  const JeuMains({super.key});
  @override
  State<JeuMains> createState() => _Ma();
}

class _Ma extends State<JeuMains> {
  static const mains = ['✊', '✋', '✌️'];
  int? moi, tel;
  int gagnes = 0, perdus = 0;

  void jouer(int k) {
    final autre = Random().nextInt(3);
    HapticFeedback.mediumImpact();
    setState(() {
      moi = k;
      tel = autre;
      if ((k - autre + 3) % 3 == 1) {
        gagnes++;
        jouerSon('gagne');
        gagner(2);
      } else if (k != autre) {
        perdus++;
        jouerSon('piege');
      }
    });
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Text('${t('Toi', 'You')} $gagnes   —   $perdus ${t('Téléphone', 'Phone')}', textAlign: TextAlign.center, style: st(20, clair)),
        const SizedBox(height: 16),
        Container(
            height: 210,
            decoration: neon(const Color(0xFF0E9FB5)),
            alignment: Alignment.center,
            child: moi == null
                ? Text(t('Choisis ta main', 'Pick your hand'), style: st(22))
                : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('${mains[moi!]}  VS  ${mains[tel!]}', style: st(52)),
                    const SizedBox(height: 8),
                    Text(moi == tel ? t('Égalité', 'Tie') : (moi! - tel! + 3) % 3 == 1 ? t('Gagné !', 'You win!') : t('Perdu', 'You lose'), style: st(22)),
                  ])),
        const SizedBox(height: 18),
        Row(children: [
          for (var k = 0; k < 3; k++)
            Expanded(child: Presse(onTap: () => jouer(k), child: Container(height: 100, margin: const EdgeInsets.symmetric(horizontal: 5), alignment: Alignment.center, decoration: verre(), child: Text(mains[k], style: const TextStyle(fontSize: 50))))),
        ]),
      ]);
}
