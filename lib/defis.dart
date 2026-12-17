import 'dart:async';
import 'package:flutter/material.dart';
import 'commun.dart';
import 'contenu.dart';
import 'gages.dart';

const genres = <String, (IconData, Color)>{
  'Physique|Physical': (Icons.fitness_center_rounded, Color(0xFFE11D48)),
  'Cerveau|Brain': (Icons.psychology_rounded, Color(0xFF3B82F6)),
  'Créatif|Creative': (Icons.brush_rounded, Color(0xFF9D5CFF)),
  'Social|Social': (Icons.groups_rounded, Color(0xFF0E9F6E)),
};

class PageQuestions extends StatefulWidget {
  const PageQuestions({super.key});
  @override
  State<PageQuestions> createState() => _Q();
}

class _Q extends State<PageQuestions> {
  String theme = questions.keys.first;
  int k = 0;

  @override
  Widget build(BuildContext context) {
    final liste = questions[theme]!;
    final q = liste[k % liste.length];
    return Scaffold(
        appBar: AppBar(title: const Text('Questions')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Wrap(spacing: 8, children: [
            for (final e in questions.keys)
              ChoiceChip(label: Text(l(e)), selected: e == theme, onSelected: (_) => setState(() {
                    theme = e;
                    k = 0;
                  }))
          ]),
          const SizedBox(height: 16),
          Container(
              padding: const EdgeInsets.all(24),
              decoration: neon(bleu),
              child: Column(children: [
                Text('${k % liste.length + 1} / ${liste.length}', style: st(12, cyan)),
                const SizedBox(height: 12),
                Text(l(q), textAlign: TextAlign.center, style: st(22)),
                const SizedBox(height: 20),
                FilledButton(
                    onPressed: () => saisir(context, l(q), (s) {
                          publier('${l(q)} → $s');
                          gagner(5);
                          message(t('Réponse publiée · +5 pts', 'Answer posted · +5 pts'));
                        }),
                    child: Text(t('Répondre et publier', 'Answer and post'))),
                TextButton(onPressed: () => setState(() => k++), child: Text(t('Question suivante →', 'Next question →'), style: st(14))),
              ])),
        ]));
  }
}

class PageDefis extends StatefulWidget {
  const PageDefis({super.key});
  @override
  State<PageDefis> createState() => _D();
}

class _D extends State<PageDefis> {
  String? genre;

  @override
  Widget build(BuildContext context) {
    final liste = defis.where((d) => genre == null || d.genre == genre).toList();
    final faits = memoire.getStringList('faits') ?? [];
    return Scaffold(
        appBar: AppBar(title: Text(t('Défis', 'Dares'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
              padding: const EdgeInsets.all(20),
              decoration: neon(bleu),
              child: Row(children: [
                SizedBox(
                    width: 74,
                    height: 74,
                    child: Stack(fit: StackFit.expand, children: [
                      CircularProgressIndicator(value: faits.length / defis.length, strokeWidth: 7, color: cyan, backgroundColor: Colors.white24),
                      Center(child: Text('${faits.length}', style: st(24))),
                    ])),
                const SizedBox(width: 18),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('Défis réussis', 'Dares completed'), style: st(18)),
                  Text('${faits.length} / ${defis.length}  ·  ${t('Niveau', 'Level')} $niveau', style: st(13, cyan)),
                ])),
              ])),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: Text(t('Tous', 'All')), selected: genre == null, onSelected: (_) => setState(() => genre = null)),
            for (final g in genres.keys) ChoiceChip(label: Text(l(g)), selected: genre == g, onSelected: (_) => setState(() => genre = g)),
          ]),
          const SizedBox(height: 14),
          for (final d in liste) carte(d, faits.contains(d.texte)),
        ]));
  }

  Widget carte(Defi d, bool fait) {
    final (ic, c) = genres[d.genre]!;
    return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Presse(
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => PageChrono(d)));
              if (mounted) setState(() {});
            },
            child: Container(
                padding: const EdgeInsets.all(14),
                decoration: verre(c),
                child: Row(children: [
                  Container(width: 50, height: 50, decoration: neon(c).copyWith(borderRadius: BorderRadius.circular(16)), child: Icon(ic, color: Colors.white)),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l(d.texte), style: st(15, clair)),
                    const SizedBox(height: 4),
                    Text('${d.secondes} s  ·  +${d.points} pts', style: TextStyle(color: doux, fontSize: 12)),
                  ])),
                  Icon(fait ? Icons.check_circle_rounded : Icons.play_circle_fill_rounded, color: fait ? vert : accent, size: 30),
                ]))));
  }
}

class PageChrono extends StatefulWidget {
  final Defi d;
  const PageChrono(this.d, {super.key});
  @override
  State<PageChrono> createState() => _H();
}

class _H extends State<PageChrono> {
  late int reste = widget.d.secondes;
  Timer? minuteur;
  bool reussi = false;

  void lancer() {
    minuteur?.cancel();
    setState(() {
      reste = widget.d.secondes;
      minuteur = Timer.periodic(const Duration(seconds: 1), (m) {
        setState(() {
          reste--;
          if (reste <= 0) {
            m.cancel();
            minuteur = null;
          }
        });
      });
    });
  }

  void valider() {
    minuteur?.cancel();
    final faits = memoire.getStringList('faits') ?? [];
    if (!faits.contains(widget.d.texte)) memoire.setStringList('faits', [...faits, widget.d.texte]);
    gagner(widget.d.points);
    setState(() {
      minuteur = null;
      reussi = true;
    });
  }

  @override
  void dispose() {
    minuteur?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d, actif = minuteur != null;
    final (ic, c) = genres[d.genre]!;
    return Scaffold(
        backgroundColor: const Color(0xFF060A1C),
        appBar: AppBar(backgroundColor: Colors.transparent, foregroundColor: Colors.white, title: Text(l(d.genre))),
        body: ListView(padding: const EdgeInsets.all(28), children: [
          Icon(ic, color: c, size: 44),
          const SizedBox(height: 14),
          Text(l(d.texte), textAlign: TextAlign.center, style: st(24)),
          const SizedBox(height: 36),
          Center(
              child: SizedBox(
                  width: 230,
                  height: 230,
                  child: Stack(fit: StackFit.expand, children: [
                    TweenAnimationBuilder<double>(
                        tween: Tween(end: reste / d.secondes),
                        duration: const Duration(milliseconds: 900),
                        builder: (_, v, __) => CircularProgressIndicator(value: v, strokeWidth: 14, color: reussi ? vert : cyan, backgroundColor: Colors.white12)),
                    Center(child: reussi ? const Icon(Icons.verified_rounded, color: vert, size: 110) : Text('$reste', style: st(72))),
                  ]))),
          const SizedBox(height: 36),
          if (reussi) ...[
            Text('+${d.points} pts', textAlign: TextAlign.center, style: st(28, cyan)),
            const SizedBox(height: 16),
            FilledButton(
                onPressed: () {
                  publier('Défi réussi · ${l(d.texte)}');
                  Navigator.pop(context);
                },
                child: Text(t('Publier mon exploit', 'Share it'))),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(t('Retour aux défis', 'Back to dares'), style: st(14))),
          ] else ...[
            if (reste <= 0) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(t('Temps écoulé', 'Time is up'), textAlign: TextAlign.center, style: st(16, rose))),
            FilledButton(
                onPressed: actif ? valider : lancer,
                child: Text(actif
                    ? t('J’ai réussi', 'I did it')
                    : reste <= 0
                        ? t('Recommencer', 'Try again')
                        : t('Démarrer', 'Start'))),
          ],
        ]));
  }
}
