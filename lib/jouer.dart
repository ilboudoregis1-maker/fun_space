import 'entree_plateau.dart';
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
      const jeux = [PageRoueChoix(), JeuVerite(), JeuMorpion(), JeuMemoire()];
      aller(context, Scaffold(appBar: AppBar(title: Text(nom)), body: SafeArea(child: SizedBox.expand(child: jeux[k]))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final noms = [t('La roue', 'Wheel'), t('Vérité / Action', 'Truth / Dare'), t('Morpion', 'Tic-tac-toe'), 'Memory', t('Tu préfères ?', 'Would you rather?')];
    const icones = [Icons.casino_rounded, Icons.theater_comedy_rounded, Icons.grid_3x3_rounded, Icons.style_rounded, Icons.compare_arrows_rounded];
    const duos = [
      [Color(0xFF00C9A7), Color(0xFF0072FF)],
      [Color(0xFFFF5FA2), Color(0xFF8B2CFF)],
      [Color(0xFF4776E6), Color(0xFF8E54E9)],
      [Color(0xFFFF9A2E), Color(0xFFFF3D6E)],
      [Color(0xFF7B2FFF), Color(0xFF00C6FF)],
    ];

    Widget tuile(int rang, List<Color> c, IconData ic, String nom, String sous, double h, VoidCallback f) => Apparait(
        delai: 70 * rang,
        Presse(
            onTap: f,
            child: Container(
                height: h,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: c),
                    boxShadow: [BoxShadow(color: c.last.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 8))]),
                child: Stack(children: [
                  Positioned(right: -18, top: -12, child: Transform.rotate(angle: -0.25, child: Icon(ic, size: h * 0.82, color: Colors.white24))),
                  Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
                        Icon(ic, color: Colors.white, size: 30),
                        const Spacer(),
                        Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(18, Colors.white)),
                        if (sous.isNotEmpty) Text(sous, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      ])),
                ]))));

    Widget jeu(int k) => tuile(k + 2, duos[k], icones[k], noms[k], '', 132, () => ouvrir(k, noms[k]));

    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      tuile(0, const [Color(0xFFFFB300), Color(0xFFEC4899), Color(0xFF6D28D9)], Icons.emoji_events_rounded, t('Tour de Défis', 'Challenge tour'), t('Gagne le tournoi', 'Win the tour'), 170, () => aller(context, const PageEntreePlateau())),
      const SizedBox(height: 14),
      tuile(1, const [Color(0xFF0B1E6D), Color(0xFF2563EB)], Icons.public_rounded, t('Jouer en ligne', 'Play online'), t('Crée une salle et invite', 'Create a room and invite'), 120, () => aller(context, PagePartie(code: _codeSalle()))),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: rejoindreSalle, icon: const Icon(Icons.login_rounded), label: Text(t('J’ai un code', 'I have a code')))),
        const SizedBox(width: 10),
        Expanded(child: OutlinedButton.icon(onPressed: () => lancerLocal(5, ''), icon: const Icon(Icons.phone_android_rounded), label: Text(t('Sur ce tél.', 'This phone')))),
      ]),
      const SizedBox(height: 14),
      Row(children: [Expanded(child: jeu(0)), const SizedBox(width: 14), Expanded(child: jeu(1))]),
      const SizedBox(height: 14),
      Row(children: [Expanded(child: jeu(2)), const SizedBox(width: 14), Expanded(child: jeu(3))]),
      const SizedBox(height: 14),
      jeu(4),
    ]);
  }
}

class JeuMorpion extends StatefulWidget {
  const JeuMorpion({super.key});
  @override
  State<JeuMorpion> createState() => _Mo();
}

class _Mo extends State<JeuMorpion> with SingleTickerProviderStateMixin {
  static const lignes = [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]];
  static const cx = Color(0xFF7B2FFF), co = Color(0xFFF0309A);
  List<String> c = List.filled(9, '');
  String tour = 'X';
  bool contreTel = true;
  int scoreX = 0, scoreO = 0;
  late final AnimationController pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat(reverse: true);

  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  List<int>? get gain {
    for (final l in lignes) {
      if (c[l[0]] != '' && c[l[0]] == c[l[1]] && c[l[1]] == c[l[2]]) return l;
    }
    return null;
  }

  bool get fini => gain != null || c.contains('') == false;

  int? cherche(String s) {
    for (final l in lignes) {
      final v = [c[l[0]], c[l[1]], c[l[2]]];
      if (v.where((e) => e == s).length == 2 && v.contains('')) return l[v.indexOf('')];
    }
    return null;
  }

  void poser(int k, {bool ordi = false}) {
    if (c[k] != '' || fini) return;
    if (contreTel && tour == 'O' && ordi == false) return;
    HapticFeedback.selectionClick();
    setState(() {
      c[k] = tour;
      tour = tour == 'X' ? 'O' : 'X';
    });
    final g = gain;
    if (g != null) {
      setState(() {
        if (c[g[0]] == 'X') {
          scoreX++;
        } else {
          scoreO++;
        }
      });
      gagner(5);
      return;
    }
    if (contreTel == false || fini || tour != 'O') return;
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted == false || fini) return;
      final libres = [for (var i = 0; i < 9; i++) if (c[i] == '') i]..shuffle();
      poser(cherche('O') ?? cherche('X') ?? (c[4] == '' ? 4 : null) ?? libres.first, ordi: true);
    });
  }

  void nouvelle() => setState(() {
        c = List.filled(9, '');
        tour = 'X';
      });

  Widget mode(String txt, bool actif, bool val) => Expanded(
      child: GestureDetector(
          onTap: () {
            contreTel = val;
            nouvelle();
          },
          child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(gradient: actif ? const LinearGradient(colors: [cx, co]) : null, borderRadius: BorderRadius.circular(18)),
              child: Text(txt, textAlign: TextAlign.center, style: TextStyle(color: actif ? Colors.white : doux, fontWeight: FontWeight.w800)))));

  Widget score(String s, int n, Color col) {
    final actif = fini == false && tour == s;
    return Expanded(
        child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
                color: col.withOpacity(actif ? 0.16 : 0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: col.withOpacity(actif ? 0.9 : 0.25), width: 2),
                boxShadow: actif ? [BoxShadow(color: col.withOpacity(0.35), blurRadius: 16)] : []),
            child: Column(children: [
              Icon(s == 'X' ? Icons.close_rounded : Icons.circle_outlined, color: col, size: 26),
              Text('$n', style: TextStyle(color: col, fontSize: 26, fontWeight: FontWeight.w900)),
            ])));
  }

  Widget cellule(int k) {
    final v = c[k], col = v == 'O' ? co : cx;
    final g = gain;
    final gagne = g != null && g.contains(k);
    return GestureDetector(
        onTap: () => poser(k),
        child: AnimatedBuilder(
            animation: pulse,
            builder: (_, __) => Container(
                decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [col.withOpacity(v == '' ? 0.05 : 0.18), col.withOpacity(v == '' ? 0.12 : 0.34)]),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: v == '' ? cx.withOpacity(0.2) : col.withOpacity(0.8), width: 2),
                    boxShadow: gagne ? [BoxShadow(color: col.withOpacity(0.3 + 0.4 * pulse.value), blurRadius: 10 + 18 * pulse.value)] : []),
                child: Center(
                    child: v == ''
                        ? null
                        : TweenAnimationBuilder<double>(
                            key: ValueKey('$k$v'),
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 380),
                            curve: Curves.elasticOut,
                            builder: (_, s, __) => Transform.scale(scale: s, child: Icon(v == 'X' ? Icons.close_rounded : Icons.circle_outlined, color: col, size: 64)))))));
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: cx.withOpacity(0.08), borderRadius: BorderRadius.circular(22), border: Border.all(color: cx.withOpacity(0.25))),
            child: Row(children: [mode(t('Contre le téléphone', 'Vs phone'), contreTel, true), mode(t('À deux', 'Two players'), contreTel == false, false)])),
        const SizedBox(height: 14),
        Row(children: [score('X', scoreX, cx), const SizedBox(width: 12), score('O', scoreO, co)]),
        const SizedBox(height: 18),
        AspectRatio(aspectRatio: 1, child: GridView.count(crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, physics: const NeverScrollableScrollPhysics(), children: [for (var k = 0; k < 9; k++) cellule(k)])),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: nouvelle, icon: const Icon(Icons.refresh_rounded), label: Text(t('Nouvelle manche', 'New round'))),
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
              title: Text(niveau == 100 ? '100 niveaux terminés !' : 'Bravo !'),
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
  static const mainsIc = [Icons.sports_mma_rounded, Icons.back_hand_rounded, Icons.content_cut_rounded];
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
                    Row(mainAxisSize: MainAxisSize.min, children: [Icon(mainsIc[moi!], size: 56, color: Colors.white), Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text('VS', style: st(22))), Icon(mainsIc[tel!], size: 56, color: Colors.white)]),
                    const SizedBox(height: 8),
                    Text(moi == tel ? t('Égalité', 'Tie') : (moi! - tel! + 3) % 3 == 1 ? t('Gagné !', 'You win!') : t('Perdu', 'You lose'), style: st(22)),
                  ])),
        const SizedBox(height: 18),
        Row(children: [
          for (var k = 0; k < 3; k++)
            Expanded(child: Presse(onTap: () => jouer(k), child: Container(height: 100, margin: const EdgeInsets.symmetric(horizontal: 5), alignment: Alignment.center, decoration: verre(), child: Icon(mainsIc[k], size: 46, color: const Color(0xFF0E9FB5))))),
        ]),
      ]);
}
