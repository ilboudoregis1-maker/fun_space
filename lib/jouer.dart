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

/// Onglet Jeux : la roue est affichée par défaut, les autres jeux sont à côté.
class PageJeux extends StatefulWidget {
  const PageJeux({super.key});
  @override
  State<PageJeux> createState() => _Jx();
}

class _Jx extends State<PageJeux> {
  int jeu = 0;

  @override
  Widget build(BuildContext context) {
    final noms = [t('La roue', 'Wheel'), t('Vérité / Action', 'Truth / Dare'), t('Morpion', 'Tic-tac-toe'), 'Memory', t('Dé & pièce', 'Dice & coin'), t('Tu préfères ?', 'Would you rather?'), t('À plusieurs', 'Multiplayer')];
    const icones = [Icons.casino_rounded, Icons.theater_comedy_rounded, Icons.grid_3x3_rounded, Icons.style_rounded, Icons.filter_5_rounded, Icons.compare_arrows_rounded, Icons.groups_rounded];
    const teintes = [Color(0xFF14B86A), Color(0xFFF0309A), Color(0xFF3B82F6), Color(0xFF9D5CFF), Color(0xFFFF8A1F), Color(0xFFD9690F), Color(0xFF7B2FFF)];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.9,
          children: [
            for (var k = 0; k < noms.length; k++)
              Presse(
                  onTap: () {
                    if (k == 5) {
                      aller(context, const PagePrefere());
                    } else if (k == 6) {
                      aller(context, const PageSalle());
                    } else {
                      setState(() => jeu = k);
                    }
                  },
                  child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: jeu == k ? teintes[k] : surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: teintes[k].withOpacity(jeu == k ? 0 : 0.35))),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: (jeu == k ? Colors.white : teintes[k]).withOpacity(0.18), borderRadius: BorderRadius.circular(12)),
                          child: Icon(icones[k], color: jeu == k ? Colors.white : teintes[k], size: 22),
                        ),
                        const SizedBox(height: 6),
                        Text(noms[k], maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: st(10, jeu == k ? Colors.white : clair)),
                      ]))),
          ],
        ),
      ),
      Expanded(child: IndexedStack(index: jeu, children: const [PageRoue(), JeuVerite(), JeuMorpion(), JeuMemoire(), JeuDes()])),
    ]);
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
    if (g != '') HapticFeedback.heavyImpact();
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

class JeuMemoire extends StatefulWidget {
  const JeuMemoire({super.key});
  @override
  State<JeuMemoire> createState() => _Me();
}

class _Me extends State<JeuMemoire> {
  static const formes = [Icons.rocket_launch_rounded, Icons.casino_rounded, Icons.bubble_chart_rounded, Icons.pets_rounded, Icons.local_florist_rounded, Icons.sports_soccer_rounded, Icons.music_note_rounded, Icons.star_rounded];
  static const teintes = [Color(0xFF3B82F6), Color(0xFFFF8A1F), Color(0xFF9D5CFF), Color(0xFF14B86A), Color(0xFFF0309A), Color(0xFF0E9FB5), Color(0xFFFFB020), Color(0xFFE11D48)];
  late List<int> cartes;
  final trouvees = <int>{};
  final vues = <int>[];
  int coups = 0, partie = 0;

  @override
  void initState() {
    super.initState();
    melanger();
  }

  void melanger() {
    cartes = [for (var r = 0; r < 2; r++) for (var k = 0; k < formes.length; k++) k]..shuffle();
    trouvees.clear();
    vues.clear();
    coups = 0;
    partie++;
  }

  void toucher(int k) {
    if (vues.length == 2 || vues.contains(k) || trouvees.contains(k)) return;
    HapticFeedback.selectionClick();
    setState(() => vues.add(k));
    if (vues.length < 2) return;
    coups++;
    final manche = partie;
    Timer(const Duration(milliseconds: 700), () {
      if (!mounted || manche != partie) return;
      setState(() {
        if (cartes[vues[0]] == cartes[vues[1]]) {
          trouvees.addAll(vues);
          if (trouvees.length == cartes.length) {
            gagner(15);
            final record = memoire.getInt('memory') ?? 999;
            if (coups < record) memoire.setInt('memory', coups);
          }
        }
        vues.clear();
      });
    });
  }

  Widget carteDos() => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [surface, Color.lerp(surface, violet, 0.22)!]),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: violet.withOpacity(0.35)),
          boxShadow: [BoxShadow(color: violet.withOpacity(0.18), blurRadius: 12, offset: const Offset(0, 5))],
        ),
        child: Icon(Icons.auto_awesome_rounded, color: violet, size: 26),
      );

  Widget carteFace(int k) {
    final f = cartes[k];
    final trouvee = trouvees.contains(k);
    final c = trouvee ? vert : teintes[f];
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c, width: 2),
        boxShadow: [BoxShadow(color: c.withOpacity(0.25), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(color: c.withOpacity(0.15), shape: BoxShape.circle),
        child: Icon(formes[f], color: c, size: 26),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Text('${t('Coups', 'Moves')} : $coups   •   ${t('Record', 'Best')} : ${memoire.getInt('memory') ?? '—'}', textAlign: TextAlign.center, style: st(17, clair)),
        if (trouvees.length == cartes.length)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(t('Bravo ! +15 pts', 'Well done! +15 pts'), textAlign: TextAlign.center, style: st(20, accent))),
        const SizedBox(height: 12),
        GridView.count(crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 10, crossAxisSpacing: 10, children: [
          for (var k = 0; k < cartes.length; k++)
            Presse(
                onTap: () => toucher(k),
                child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: KeyedSubtree(
                        key: ValueKey(vues.contains(k) || trouvees.contains(k)),
                        child: vues.contains(k) || trouvees.contains(k) ? carteFace(k) : carteDos()))),
        ]),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: () => setState(melanger), icon: const Icon(Icons.shuffle_rounded), label: Text(t('Recommencer', 'Restart'))),
      ]);
}

class JeuDes extends StatefulWidget {
  const JeuDes({super.key});
  @override
  State<JeuDes> createState() => _De();
}

class _De extends State<JeuDes> {
  final _r = Random();
  int a = 1, b = 6, tours = 0;

  static const pastilles = {1: [4], 2: [0, 8], 3: [0, 4, 8], 4: [0, 2, 6, 8], 5: [0, 2, 4, 6, 8], 6: [0, 2, 3, 5, 6, 8]};

  void des() {
    HapticFeedback.mediumImpact();
    setState(() {
      a = 1 + _r.nextInt(6);
      b = 1 + _r.nextInt(6);
      tours++;
    });
  }

  Widget de(int v) => AnimatedRotation(
        turns: tours.toDouble(),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        child: Container(
          width: 124,
          height: 124,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [surface, Color.lerp(surface, accent, 0.14)!]),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: accent.withOpacity(0.35)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.14), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: GridView.count(
            crossAxisCount: 3,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              for (var k = 0; k < 9; k++)
                Center(
                  child: pastilles[v]!.contains(k)
                      ? Container(width: 16, height: 16, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [accent, violet])))
                      : null,
                ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [de(a), de(b)]),
        const SizedBox(height: 18),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
            decoration: BoxDecoration(color: accent.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
            child: Text('${t('Total', 'Total')} ${a + b}', style: st(22, clair)),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: des, icon: const Icon(Icons.casino_rounded), label: Text(t('Lancer les dés', 'Roll the dice'))),
        const SizedBox(height: 28),
        const CartePileFace(),
      ]);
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
        gagner(2);
      } else if (k != autre) {
        perdus++;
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
