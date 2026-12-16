import 'package:flutter/material.dart';
import 'langue.dart';

TextStyle st(double s, [Color c = Colors.white]) =>
    TextStyle(fontSize: s, color: c, fontWeight: FontWeight.w800);

class PageAccueil extends StatelessWidget {
  const PageAccueil({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
          child: ListView(padding: const EdgeInsets.all(16), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          TextButton(
              onPressed: () =>
                  langue.value = langue.value == 'fr' ? 'en' : 'fr',
              child: Text(t('EN', 'FR'), style: st(14, bleu))),
          Text('FUN-SPACE ⭐', style: st(24, nuit)),
          const Icon(Icons.notifications, color: nuit),
        ]),
        const SizedBox(height: 12),
        Container(
            padding: const EdgeInsets.all(24),
            decoration: deg(bleu),
            child: Row(children: [
              Expanded(
                  child: Text(
                      t('Bienvenue sur\nFUN-SPACE !\nJoue • Échange • Partage',
                          'Welcome to\nFUN-SPACE!\nPlay • Chat • Share'),
                      style: st(21))),
              const Text('🚀', style: TextStyle(fontSize: 56)),
            ])),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: carte(bleu, '💬', t('Questions & Défis', 'Questions & Dares'), t('Pose, réponds, amuse-toi !', 'Ask, answer, enjoy!'))),
          const SizedBox(width: 12),
          Expanded(child: carte(vert, '🎲', t('Hasard !', 'Random!'), t('Lance la roue, décide !', 'Spin the wheel!'))),
        ]),
        const SizedBox(height: 12),
        carte(violet, '👥', t('Communauté', 'Community'), t('Partage, réagis, participe !', 'Share, react, join in!')),
        const SizedBox(height: 20),
        Text(t('Activité récente 🔥', 'Recent activity 🔥'), style: st(19, nuit)),
        const Card(
            color: Colors.white,
            child: ListTile(
                leading: CircleAvatar(child: Icon(Icons.person)),
                title: Text('Moussa_22 : « Quel est ton plat préféré ? »'),
                subtitle: Text('❤️ 245    💬 78'))),
      ]));

  Widget carte(Color c, String emoji, String titre, String sous) => Container(
      height: 170,
      padding: const EdgeInsets.all(14),
      decoration: deg(c),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(emoji, style: const TextStyle(fontSize: 40)),
        Text(titre, textAlign: TextAlign.center, style: st(17)),
        Text(sous, textAlign: TextAlign.center, style: st(12)),
      ]));
}
