import 'sons.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'commun.dart';
import 'afrique.dart';
import 'suggestions.dart';
import 'distant.dart';
import 'gages.dart';
import 'salle.dart';

// Format : choix A|en~choix B|en~détail|en
var clePref = 'pref_Famille';

const themesPrefere = <(String, IconData, Color, String)>[
  ('⭐ Famille|⭐ Famille', Icons.star_rounded, Color(0xFFD9690F), 'Famille'),
  ('⭐ Amis|⭐ Amis', Icons.star_rounded, Color(0xFF0E9FB5), 'Amis'),
  ('⭐ Collègues|⭐ Collègues', Icons.star_rounded, Color(0xFF3B82F6), 'Collègues'),
  ('⭐ Couple|⭐ Couple', Icons.star_rounded, Color(0xFFE11D72), 'Amour'),
  ('⭐ Amis proches|⭐ Amis proches', Icons.star_rounded, Color(0xFF9D5CFF), 'Proches'),
  ('Mes questions|My questions', Icons.emoji_emotions_rounded, Color(0xFFD9690F), ''),
];

List<String> get preferences => memoire.getStringList(clePref) ?? <String>[];

class PagePrefere extends StatefulWidget {
  const PagePrefere({super.key});
  @override
  State<PagePrefere> createState() => _W();
}

class _W extends State<PagePrefere> {
  int theme = 0;
  late List<String> serie;
  int k = 0;
  int? pris;
  List<int>? monde;
  bool horsLigne = false;
  List<String> joueurs = [];
  int tour = 0;

  @override
  void initState() {
    super.initState();
    joueurs = memoire.getStringList('pref_joueurs') ?? [];
    choisirTheme(0);
  }

  void choisirTheme(int n) {
    theme = n;
    final s = themesPrefere[n].$4;
    clePref = s.isEmpty ? 'pref_perso' : 'pref_$s';
    serie = [...preferences, ...?distantes['prefere'], ...prefereAfrique]..shuffle(Random());
    k = 0;
    effacer();
  }

  void effacer() {
    pris = null;
    monde = null;
    horsLigne = false;
  }

  Future<void> voter(int n) async {
    if (pris != null) return;
    final cle = serie[k];
    final question = serie[k];
    setState(() => pris = n);
    HapticFeedback.heavyImpact();
    jouerSon('gagne');
    gagner(1);
    try {
      final r = await base.rpc('ano_voter', params: {'p_cle': cle, 'p_choix': n});
      if (mounted && question == serie[k]) setState(() => monde = [(r[0] as num).toInt(), (r[1] as num).toInt()]);
    } catch (_) {
      if (mounted && question == serie[k]) setState(() => horsLigne = true);
    }
  }

  void suivant() => setState(() {
        HapticFeedback.selectionClick();
        k = serie.isEmpty ? 0 : (k + 1) % serie.length;
        if (joueurs.isNotEmpty) tour = (tour + 1) % joueurs.length;
        effacer();
      });

  Widget moitie(int n, List<String> p, Color c, IconData ic) {
    final total = monde == null ? 0 : monde![0] + monde![1];
    final part = total == 0 ? 0.0 : monde![n] / total;
    final choisi = pris == n;
    return Expanded(
        flex: pris == null ? 10 : (choisi ? 12 : 9),
        child: TweenAnimationBuilder<double>(
            key: ValueKey('m$k$n${serie.isEmpty ? 0 : serie[k].hashCode}'),
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 550 + 180 * n),
            curve: Curves.easeOutCubic,
            builder: (_, v, w) => Transform.translate(offset: Offset((n == 0 ? -1 : 1) * 70 * (1 - v), 0), child: Opacity(opacity: v.clamp(0.0, 1.0), child: w)),
            child: Presse(
                onTap: () => voter(n),
                child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: pris == null || choisi ? 1 : 0.6,
                    child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c, Color.lerp(c, Colors.black, 0.45)!]),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: choisi ? Colors.white : Colors.white30, width: choisi ? 3 : 1.5),
                            boxShadow: [BoxShadow(color: c.withOpacity(choisi ? 0.7 : 0.35), blurRadius: choisi ? 28 : 16, offset: const Offset(0, 6))]),
                        child: Stack(children: [
                          Positioned(right: -18, bottom: -18, child: Icon(ic, size: 130, color: Colors.white12)),
                          Positioned(left: 16, top: 14, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)), child: Text(n == 0 ? 'A' : 'B', style: st(14)))),
                          Center(
                              child: SingleChildScrollView(
                                  padding: const EdgeInsets.fromLTRB(18, 34, 18, 18),
                                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                                    Text(l(p[n]), textAlign: TextAlign.center, style: st(l(p[n]).length > 40 ? 21 : 27)),
                                    if (monde != null) ...[
                                      const SizedBox(height: 12),
                                      ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: part), duration: const Duration(milliseconds: 700), curve: Curves.easeOutCubic, builder: (_, w, __) => LinearProgressIndicator(value: w, minHeight: 10, backgroundColor: Colors.white24, color: Colors.white))),
                                      const SizedBox(height: 6),
                                      Text('${(part * 100).round()} %', style: st(22)),
                                    ],
                                    if (choisi) Padding(padding: const EdgeInsets.only(top: 8), child: Text(t('TON CHOIX ✓', 'YOUR PICK ✓'), style: st(12))),
                                  ]))),
                        ]))))));
  }

  void ajouterJoueur() => saisir(context, t('Nom du joueur', 'Player name'), (s) {
        final n = s.trim();
        if (n.isEmpty) return;
        setState(() => joueurs = [...joueurs, n]);
        memoire.setStringList('pref_joueurs', joueurs);
      });

  void gererJoueurs() => showModalBottomSheet(
      context: context,
      builder: (d) => StatefulBuilder(
          builder: (_, maj) => SizedBox(
              height: 360,
              child: ListView(padding: const EdgeInsets.all(12), children: [
                Text(t('Joueurs', 'Players'), style: st(20, clair)),
                const SizedBox(height: 8),
                FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(d);
                      ajouterJoueur();
                    },
                    icon: const Icon(Icons.add),
                    label: Text(t('Ajouter un joueur', 'Add a player'))),
                for (final j in joueurs)
                  ListTile(
                      title: Text(j, style: TextStyle(color: clair)),
                      trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () {
                            joueurs = [...joueurs]..remove(j);
                            memoire.setStringList('pref_joueurs', joueurs);
                            if (tour >= joueurs.length) tour = 0;
                            maj(() {});
                            setState(() {});
                          })),
              ]))));

  Widget bandeau(Color c) {
    if (joueurs.isEmpty) {
      return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: TextButton.icon(onPressed: ajouterJoueur, icon: const Icon(Icons.group_add_rounded), label: Text(t('Ajouter des joueurs', 'Add players'))));
    }
    final nom = joueurs[tour % joueurs.length];
    return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
        child: Row(children: [
          TweenAnimationBuilder<double>(
              key: ValueKey('av$tour$nom'),
              tween: Tween(begin: 0.5, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (_, v, w) => Transform.scale(scale: v, child: w),
              child: CircleAvatar(radius: 20, backgroundColor: c, child: Text(nom[0].toUpperCase(), style: st(18)))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('AU TOUR DE', 'TURN OF'), style: st(10, c).copyWith(letterSpacing: 3)),
            AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (w, an) => ScaleTransition(scale: an, child: w),
                child: Text(nom, key: ValueKey('$nom$tour'), maxLines: 1, overflow: TextOverflow.ellipsis, style: st(22, clair))),
          ])),
          IconButton(tooltip: t('Joueurs', 'Players'), icon: const Icon(Icons.groups_rounded), onPressed: gererJoueurs),
        ]));
  }

  void relancer() => setState(() {
        serie = [...preferences]..shuffle(Random());
        k = 0;
        effacer();
      });

  void ajouterQuestion() => saisir(context, t('Tes 2 choix : ligne 1 = A, ligne 2 = B', 'Your 2 choices: line 1 = A, line 2 = B'), (s) {
        String n(String x) => x.replaceAll('|', ' ').replaceAll('~', ' ').trim();
        final lignes = s.split('\n').map(n).where((x) => x.isNotEmpty).toList();
        if (lignes.length < 2) {
          message(t('Écris deux choix : un par ligne', 'Write two choices, one per line'));
          return;
        }
        memoire.setStringList(clePref, [...preferences, '${lignes[0]}~${lignes[1]}~']);
        relancer();
      });

  void gerer() => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (d) => StatefulBuilder(builder: (_, maj) {
                return SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: ListView(padding: const EdgeInsets.all(12), children: [
                      Text(t('Mes questions', 'My questions'), style: st(20, clair)),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(d);
                            ajouterQuestion();
                          },
                          icon: const Icon(Icons.add),
                          label: Text(t('Ajouter une question', 'Add a question'))),
                      for (final x in preferences)
                        ListTile(
                            title: Text('${x.split('~')[0]}  /  ${x.split('~')[1]}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: clair)),
                            trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () {
                                  memoire.setStringList(clePref, [...preferences]..remove(x));
                                  maj(() {});
                                })),
                    ]));
              })).then((_) {
        if (mounted) relancer();
      });

  Widget vide() => Scaffold(
      appBar: AppBar(title: Text(t('Tu préfères ?', 'Would you rather?'))),
      body: SafeArea(
          child: Center(
              child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.compare_arrows_rounded, size: 64, color: doux),
                    const SizedBox(height: 16),
                    Text(t('Aucune question pour l’instant', 'No questions yet'), style: st(20, clair)),
                    const SizedBox(height: 8),
                    Text(t('Écris toi-même tes « Tu préfères ? » : deux choix, A et B.', 'Write your own “Would you rather?”: two choices, A and B.'), textAlign: TextAlign.center, style: TextStyle(color: doux)),
                    const SizedBox(height: 20),
                    FilledButton.icon(onPressed: ajouterQuestion, icon: const Icon(Icons.add), label: Text(t('Ajouter une question', 'Add a question'))),
                  ])))));

  @override
  Widget build(BuildContext context) {
    if (serie.isEmpty) return vide();
    final p = serie[k].split('~');
    final th = themesPrefere[theme];
    return Scaffold(
        appBar: AppBar(title: Text(t('Tu préfères ?', 'Would you rather?')), actions: [
          IconButton(tooltip: t('Mes questions', 'My questions'), icon: const Icon(Icons.edit_note_rounded), onPressed: gerer),
          IconButton(tooltip: t('Jouer en ligne', 'Play online'), icon: const Icon(Icons.groups_rounded), onPressed: () => aller(context, const PageSalle())),
        ]),
        body: SafeArea(
            child: Column(children: [
          SizedBox(
              height: 64,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), children: [
                for (var n = 0; n < themesPrefere.length; n++)
                  Presse(
                      onTap: () async {
                        if (await autorise(context, themesPrefere[n].$4) && mounted) setState(() => choisirTheme(n));
                      },
                      child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.all(6),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(color: n == theme ? themesPrefere[n].$3 : surface, borderRadius: BorderRadius.circular(26)),
                          child: Row(children: [
                            Icon(themesPrefere[n].$2, size: 20, color: n == theme ? Colors.white : themesPrefere[n].$3),
                            const SizedBox(width: 8),
                            Text(l(themesPrefere[n].$1), style: st(13, n == theme ? Colors.white : clair)),
                          ]))),
              ])),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: (k + 1) / serie.length, minHeight: 6, color: th.$3, backgroundColor: surface))),
          Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 4), child: Text(l(p[2]), textAlign: TextAlign.center, maxLines: 2, style: TextStyle(color: doux, fontSize: 14))),
          bandeau(th.$3),
          moitie(0, p, th.$3, th.$2),
          TweenAnimationBuilder<double>(key: ValueKey('ou$k'), tween: Tween(begin: 0.0, end: 1.0), duration: const Duration(milliseconds: 600), curve: Curves.elasticOut, builder: (_, v, w) => Transform.scale(scale: v, child: Transform.rotate(angle: (1 - v) * 3, child: w)), child: CircleAvatar(radius: 22, backgroundColor: surface, child: Text(t('OU', 'OR'), style: st(14, clair)))),
          moitie(1, p, const Color(0xFF3B47C4), Icons.bolt_rounded),
          SizedBox(
              height: 26,
              child: Center(
                  child: Text(
                      monde != null
                          ? '${monde![0] + monde![1]} ${t('votes dans le monde', 'votes worldwide')}'
                          : horsLigne
                              ? t('Pourcentages indisponibles', 'Percentages unavailable')
                              : pris == null
                                  ? t('Touche ton camp', 'Tap your side')
                                  : '',
                      style: TextStyle(color: doux, fontSize: 12)))),
          Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Row(children: [
                IconButton.filledTonal(
                    tooltip: t('Expliquer et publier', 'Explain and post'),
                    onPressed: pris == null
                        ? null
                        : () => saisir(context, t('Pourquoi ce choix ?', 'Why this choice?'), (s) {
                              publier('${t('Je préfère', 'I’d rather')} : ${l(p[pris!])}. $s');
                              message(t('Choix publié', 'Choice posted'));
                            }),
                    icon: const Icon(Icons.forum_rounded)),
                const SizedBox(width: 10),
                Expanded(child: FilledButton(style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)), onPressed: suivant, child: Text(t('Suivant →', 'Next →')))),
              ])),
        ])));
  }
}
