import 'package:flutter/material.dart';
import 'commun.dart';
import 'defis.dart';

class PageAccueil extends StatelessWidget {
  final ValueChanged<int> aller;
  const PageAccueil(this.aller, {super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        entete(),
        Container(
            padding: const EdgeInsets.all(24),
            decoration: neon(bleu),
            child: Row(children: [
              Expanded(child: Text(t('Bienvenue sur\nFUN-SPACE !\nJoue • Échange • Partage', 'Welcome to\nFUN-SPACE!\nPlay • Chat • Share'), style: st(21))),
              const Text('🚀', style: TextStyle(fontSize: 58)),
            ])),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: carte(bleu, '💬', t('Questions & Défis', 'Questions & Dares'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PageDefis())))),
          const SizedBox(width: 12),
          Expanded(child: carte(vert, '🎲', t('Hasard !', 'Random!'), () => aller(1))),
        ]),
        const SizedBox(height: 14),
        carte(violet, '👥', t('Communauté', 'Community'), () => aller(3)),
        titre(t('Activité récente 🔥', 'Recent activity 🔥')),
        for (final p in posts.value.take(3))
          boite(Text('${p.auteur} : ${p.texte}\n❤️ ${p.likes}   💬 ${p.com.length}', style: st(14, nuit))),
      ]);

  Widget carte(Color c, String e, String nom, VoidCallback f) => GestureDetector(
      onTap: f,
      child: Container(
          height: 150,
          decoration: neon(c),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(e, style: const TextStyle(fontSize: 46)),
            Text(nom, textAlign: TextAlign.center, style: st(17)),
            const Icon(Icons.arrow_circle_right, color: Colors.white),
          ])));
}
