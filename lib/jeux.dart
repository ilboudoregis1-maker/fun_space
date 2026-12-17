import 'dart:math';
import 'package:flutter/material.dart';
import 'commun.dart';
import 'contenu.dart';
import 'gages.dart';

class PageQuiz extends StatefulWidget {
  const PageQuiz({super.key});
  @override
  State<PageQuiz> createState() => _Z();
}

class _Z extends State<PageQuiz> {
  late List<Quiz> serie;
  late List<String> choix;
  int k = 0, score = 0;
  String? pris;

  @override
  void initState() {
    super.initState();
    recommencer();
  }

  void recommencer() {
    serie = ([...quiz]..shuffle()).take(10).toList();
    k = score = 0;
    preparer();
  }

  void preparer() {
    pris = null;
    if (k < serie.length) choix = [...serie[k].choix]..shuffle();
  }

  void repondre(String c) {
    if (pris != null) return;
    setState(() {
      pris = c;
      if (c == serie[k].choix.first) {
        score++;
        gagner(10);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: ListView(padding: const EdgeInsets.all(16), children: k >= serie.length ? fin() : jeu()));

  List<Widget> fin() => [
        Container(
            padding: const EdgeInsets.all(30),
            decoration: neon(violet),
            child: Column(children: [
              const Icon(Icons.emoji_events_rounded, color: ambre, size: 110),
              Text('$score / ${serie.length}', style: st(46)),
              Text('+${score * 10} pts', style: st(18, cyan)),
              const SizedBox(height: 16),
              FilledButton(onPressed: () => setState(recommencer), child: Text(t('Rejouer', 'Play again'))),
              TextButton(
                  onPressed: () {
                    publier('Quiz · $score/${serie.length}');
                    message(t('Score publié', 'Score posted'));
                  },
                  child: Text(t('Publier mon score', 'Post my score'), style: st(14))),
            ]))
      ];

  List<Widget> jeu() {
    final q = serie[k];
    return [
      LinearProgressIndicator(value: (k + 1) / serie.length, color: accent),
      const SizedBox(height: 16),
      Container(
          padding: const EdgeInsets.all(24),
          decoration: neon(bleu),
          child: Text(l(q.q), textAlign: TextAlign.center, style: st(21))),
      const SizedBox(height: 16),
      for (final c in choix)
        Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Presse(
                onTap: () => repondre(c),
                child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: verre().copyWith(color: pris == null ? surface : c == q.choix.first ? vert : c == pris ? Colors.red.shade700 : surface),
                    child: Text(l(c), style: st(16, pris != null && (c == q.choix.first || c == pris) ? Colors.white : clair))))),
      if (pris != null)
        FilledButton(
            onPressed: () => setState(() {
                  k++;
                  preparer();
                }),
            child: Text(t('Continuer', 'Continue'))),
    ];
  }
}

class PagePrefere extends StatefulWidget {
  const PagePrefere({super.key});
  @override
  State<PagePrefere> createState() => _W();
}

class _W extends State<PagePrefere> {
  int k = Random().nextInt(preferences.length);
  int? pris;

  @override
  Widget build(BuildContext context) {
    final duo = preferences[k].split('~');
    return Scaffold(
        appBar: AppBar(title: Text(t('Tu préfères ?', 'Would you rather?'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          for (var n = 0; n < 2; n++) ...[
            Presse(
                onTap: () => setState(() => pris = n),
                child: Container(
                    height: 170,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(16),
                    decoration: neon(n == 0 ? bleu : rose).copyWith(border: Border.all(color: pris == n ? Colors.white : Colors.white24, width: pris == n ? 4 : 1)),
                    child: Text(l(duo[n]), textAlign: TextAlign.center, style: st(24)))),
            if (n == 0) Padding(padding: const EdgeInsets.all(12), child: Center(child: Text(t('OU', 'OR'), style: st(18, doux)))),
          ],
          const SizedBox(height: 16),
          if (pris != null)
            OutlinedButton(
                onPressed: () {
                  publier('${t('Je préfère', 'I’d rather')} : ${l(duo[pris!])}');
                  message(t('Choix publié', 'Choice posted'));
                },
                child: Text(t('Publier mon choix', 'Post my choice'))),
          FilledButton(
              onPressed: () => setState(() {
                    k = (k + 1) % preferences.length;
                    pris = null;
                  }),
              child: Text(t('Suivant →', 'Next →'))),
        ]));
  }
}
