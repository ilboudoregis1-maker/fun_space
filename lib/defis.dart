import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'commun.dart';
import 'contenu.dart';
import 'gages.dart';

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
        appBar: AppBar(title: Text(t('Questions', 'Questions'))),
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
                          message(t('Réponse publiée • +5 pts', 'Answer posted • +5 pts'));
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
  static const duree = 30;
  int k = Random().nextInt(defis.length);
  int reste = duree;
  Timer? minuteur;

  void arreter() {
    minuteur?.cancel();
    minuteur = null;
  }

  void lancer() {
    arreter();
    setState(() => reste = duree);
    minuteur = Timer.periodic(const Duration(seconds: 1), (m) {
      setState(() => reste--);
      if (reste <= 0) {
        arreter();
        setState(() {});
        message(t('Temps écoulé ⏱', 'Time is up ⏱'));
      }
    });
    setState(() {});
  }

  void suivant() {
    arreter();
    setState(() {
      k = (k + 1) % defis.length;
      reste = duree;
    });
  }

  @override
  void dispose() {
    arreter();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actif = minuteur != null;
    return Scaffold(
        appBar: AppBar(title: Text(t('Défis', 'Dares'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
              padding: const EdgeInsets.all(24),
              decoration: neon(violet),
              child: Column(children: [
                Text(l(defis[k]), textAlign: TextAlign.center, style: st(22)),
                const SizedBox(height: 24),
                SizedBox(
                    width: 150,
                    height: 150,
                    child: Stack(fit: StackFit.expand, children: [
                      CircularProgressIndicator(value: reste / duree, strokeWidth: 10, color: cyan, backgroundColor: Colors.white24),
                      Center(child: Text('$reste', style: st(48))),
                    ])),
                const SizedBox(height: 24),
                FilledButton(
                    onPressed: actif
                        ? () {
                            gagner(20);
                            message(t('Réussi • +20 pts 🏆', 'Done • +20 pts 🏆'));
                            suivant();
                          }
                        : lancer,
                    child: Text(actif ? t('J’ai réussi !', 'I did it!') : t('Relever le défi', 'Take the dare'))),
                TextButton(onPressed: suivant, child: Text(t('Passer', 'Skip'), style: st(14))),
              ])),
        ]));
  }
}
