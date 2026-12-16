import 'dart:async';
import 'package:flutter/material.dart';
import 'commun.dart';
import 'gages.dart';

class PageDefis extends StatefulWidget {
  const PageDefis({super.key});
  @override
  State<PageDefis> createState() => _D();
}

class _D extends State<PageDefis> {
  static const questions = {
    '❤️ Amour|❤️ Love': 'Quel est ton plus beau souvenir ?|What is your best memory?',
    '😀 Humour|😀 Humor': 'Ta plus grosse honte ?|Your most awkward moment?',
    '🎓 Culture|🎓 Culture': 'Quel pays rêves-tu de visiter ?|Which country do you dream of visiting?',
    '🎮 Jeux|🎮 Games': 'Quel est ton jeu préféré ?|What is your favourite game?',
  };
  String q = 'Quel est ton super pouvoir préféré ?|Which superpower would you pick?';
  int reste = 0;
  Timer? minuteur;
  void chrono() {
    minuteur?.cancel();
    setState(() => reste = 10);
    minuteur = Timer.periodic(const Duration(seconds: 1), (m) {
      setState(() => reste--);
      if (reste == 0) m.cancel();
    });
  }

  @override
  void dispose() {
    minuteur?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(t('Questions & Défis', 'Questions & Dares'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
            padding: const EdgeInsets.all(24),
            decoration: neon(bleu),
            child: Column(children: [
              Text('🤔\n${l(q)}', textAlign: TextAlign.center, style: st(22)),
              FilledButton.tonal(onPressed: () => saisir(context, l(q), (s) => publier('${l(q)} → $s')), child: Text(t('Répondre →', 'Answer →'))),
            ])),
        titre(t('Défi du jour 🔥', 'Daily dare 🔥')),
        Container(
            padding: const EdgeInsets.all(20),
            decoration: neon(violet),
            child: Column(children: [
              Text('🏆 ${t('Réponds en moins de 10 secondes !', 'Answer in under 10 seconds!')}', style: st(16)),
              if (reste > 0) Text('$reste s', style: st(36)),
              FilledButton.tonal(onPressed: chrono, child: Text(t('Participer', 'Join'))),
            ])),
        titre(t('Catégories', 'Categories')),
        Wrap(spacing: 8, children: [
          for (final e in questions.entries) ActionChip(label: Text(l(e.key)), onPressed: () => setState(() => q = e.value))
        ]),
      ]));
}
