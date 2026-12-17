import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'commun.dart';
import 'gages.dart';
import 'roue.dart';
import 'prefere.dart';
import 'salle.dart';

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
    final noms = [t('La roue', 'Wheel'), t('Vérité / Action', 'Truth / Dare'), t('Morpion', 'Tic-tac-toe'), 'Memory', t('Dé & pièce', 'Dice & coin'), t('Pierre feuille', 'Rock paper'), t('Tu préfères ?', 'Would you rather?'), t('À plusieurs', 'Multiplayer')];
    const icones = [Icons.casino_rounded, Icons.theater_comedy_rounded, Icons.grid_3x3_rounded, Icons.style_rounded, Icons.filter_5_rounded, Icons.back_hand_rounded, Icons.compare_arrows_rounded, Icons.groups_rounded];
    const teintes = [Color(0xFF14B86A), Color(0xFFF0309A), Color(0xFF3B82F6), Color(0xFF9D5CFF), Color(0xFFFF8A1F), Color(0xFF0E9FB5), Color(0xFFD9690F), Color(0xFF7B2FFF)];
    return Column(children: [
      SizedBox(
          height: 82,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
            for (var k = 0; k < noms.length; k++)
              Presse(
                  onTap: () {
                    if (k == 6) {
                      aller(context, const PagePrefere());
                    } else if (k == 7) {
                      aller(context, const PageSalle());
                    } else {
                      setState(() => jeu = k);
                    }
                  },
                  child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 84,
                      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: jeu == k ? teintes[k] : surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: teintes[k].withOpacity(0.5))),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(icones[k], color: jeu == k ? Colors.white : teintes[k], size: 28),
                        const SizedBox(height: 4),
                        Text(noms[k], maxLines: 1, overflow: TextOverflow.ellipsis, style: st(10, jeu == k ? Colors.white : clair)),
                      ]))),
          ])),
      Expanded(child: IndexedStack(index: jeu, children: const [PageRoue(), JeuVerite(), JeuMorpion(), JeuMemoire(), JeuDes(), JeuMains()])),
    ]);
  }
}

class JeuVerite extends StatefulWidget {
  const JeuVerite({super.key});
  @override
  State<JeuVerite> createState() => _Ve();
}

class _Ve extends State<JeuVerite> {
  String? texte;
  bool verite = true;
  int tour = 0;
  final _r = Random();

  void tirer(bool v) {
    final cat = gages.keys.firstWhere((c) => c.startsWith(v ? 'Vérité' : 'Action'));
    final liste = casesDe(cat, 50);
    final x = liste[_r.nextInt(liste.length)].split('|');
    HapticFeedback.mediumImpact();
    setState(() {
      verite = v;
      texte = x[langue.value == 'fr' ? 1 : 2];
      tour++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final joueurs = memoire.getStringList('joueurs') ?? [pseudo.value];
    final nom = joueurs.isEmpty ? pseudo.value : joueurs[tour % joueurs.length];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('${t('Au tour de', 'Turn of')} $nom', textAlign: TextAlign.center, style: st(18, clair)),
      const SizedBox(height: 14),
      AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          transitionBuilder: (c, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack), child: c),
          child: Container(
              key: ValueKey(tour),
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 280),
              padding: const EdgeInsets.all(26),
              alignment: Alignment.center,
              decoration: neon(texte == null ? const Color(0xFF7B2FFF) : verite ? const Color(0xFF3B82F6) : const Color(0xFFE11D72)),
              child: Text(texte ?? t('Vérité ou action ?', 'Truth or dare?'), textAlign: TextAlign.center, style: st(28)))),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white), onPressed: () => tirer(true), icon: const Icon(Icons.psychology_rounded), label: Text(t('Vérité', 'Truth')))),
        const SizedBox(width: 12),
        Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE11D72), foregroundColor: Colors.white), onPressed: () => tirer(false), icon: const Icon(Icons.flash_on_rounded), label: const Text('Action'))),
      ]),
      const SizedBox(height: 10),
      Text(t('Les prénoms viennent de « À plusieurs ». Chacun peut passer.', 'Names come from “Multiplayer”. Anyone may skip.'), textAlign: TextAlign.center, style: TextStyle(color: doux)),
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
  static const images = ['🚀', '🎲', '🎈', '🦁', '🍉', '⚽', '🎵', '🌟'];
  late List<String> cartes;
  final trouvees = <int>{};
  final vues = <int>[];
  int coups = 0, partie = 0;

  @override
  void initState() {
    super.initState();
    melanger();
  }

  void melanger() {
    cartes = [...images, ...images]..shuffle();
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

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Text('${t('Coups', 'Moves')} : $coups   •   ${t('Record', 'Best')} : ${memoire.getInt('memory') ?? '—'}', textAlign: TextAlign.center, style: st(17, clair)),
        if (trouvees.length == cartes.length) Padding(padding: const EdgeInsets.only(top: 6), child: Text(t('Bravo ! 🎉 +15 pts', 'Well done! 🎉 +15 pts'), textAlign: TextAlign.center, style: st(20, accent))),
        const SizedBox(height: 12),
        GridView.count(crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 8, crossAxisSpacing: 8, children: [
          for (var k = 0; k < cartes.length; k++)
            Presse(
                onTap: () => toucher(k),
                child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: vues.contains(k) || trouvees.contains(k)
                        ? Container(key: const ValueKey(1), alignment: Alignment.center, decoration: verre(trouvees.contains(k) ? vert : ambre), child: Text(cartes[k], style: const TextStyle(fontSize: 34)))
                        : Container(key: const ValueKey(0), alignment: Alignment.center, decoration: neon(const Color(0xFF7B2FFF)).copyWith(borderRadius: BorderRadius.circular(18)), child: Text('?', style: st(28))))),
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
  bool? pile;

  void des() {
    HapticFeedback.mediumImpact();
    setState(() {
      a = 1 + _r.nextInt(6);
      b = 1 + _r.nextInt(6);
      tours++;
    });
  }

  Widget de(int v) {
    const points = {1: [4], 2: [0, 8], 3: [0, 4, 8], 4: [0, 2, 6, 8], 5: [0, 2, 4, 6, 8], 6: [0, 2, 3, 5, 6, 8]};
    return AnimatedRotation(
        turns: tours.toDouble(),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        child: Container(
            width: 130,
            height: 130,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: accent.withOpacity(0.5), blurRadius: 24)]),
            child: GridView.count(crossAxisCount: 3, physics: const NeverScrollableScrollPhysics(), padding: EdgeInsets.zero, children: [
              for (var k = 0; k < 9; k++) Center(child: points[v]!.contains(k) ? const CircleAvatar(radius: 10, backgroundColor: Color(0xFF3A0B78)) : null),
            ])));
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [de(a), de(b)]),
        const SizedBox(height: 14),
        Text('${a + b}', textAlign: TextAlign.center, style: st(44, clair)),
        FilledButton.icon(onPressed: des, icon: const Icon(Icons.casino_rounded), label: Text(t('Lancer les dés', 'Roll the dice'))),
        const SizedBox(height: 28),
        Center(
            child: Container(
                width: 130,
                height: 130,
                alignment: Alignment.center,
                decoration: neon(ambre).copyWith(borderRadius: BorderRadius.circular(65)),
                child: Text(pile == null ? '🪙' : pile! ? t('PILE', 'TAILS') : t('FACE', 'HEADS'), style: st(30)))),
        const SizedBox(height: 14),
        OutlinedButton.icon(
            onPressed: () {
              HapticFeedback.mediumImpact();
              setState(() => pile = _r.nextBool());
            },
            icon: const Icon(Icons.flip_rounded),
            label: Text(t('Pile ou face', 'Flip a coin'))),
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
