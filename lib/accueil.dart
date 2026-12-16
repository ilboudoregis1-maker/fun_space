import 'package:flutter/material.dart';
import 'commun.dart';
import 'defis.dart';

class PageAccueil extends StatelessWidget {
  final ValueChanged<int> aller;
  const PageAccueil(this.aller, {super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
        entete(),
        Apparait(Container(
            padding: const EdgeInsets.all(22),
            decoration: neon(bleu).copyWith(gradient: const LinearGradient(colors: [Color(0xFF0536C9), bleu, violet])),
            child: Row(children: [
              Expanded(child: Text(t('Bienvenue sur\nFUN-SPACE !\nJoue • Échange • Partage', 'Welcome to\nFUN-SPACE!\nPlay • Chat • Share'), style: st(20))),
              Flotte(img('rocket', 100)),
            ]))),
        const SizedBox(height: 18),
        Apparait(delai: 120, Row(children: [
          Expanded(child: carte(bleu, 'speech_balloon', t('Questions\n& Défis', 'Questions\n& Dares'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PageDefis())))),
          const SizedBox(width: 14),
          Expanded(child: carte(vert, 'game_die', t('Hasard !\nLa roue', 'Random!\nThe wheel'), () => aller(1))),
        ])),
        const SizedBox(height: 14),
        Apparait(delai: 240, carte(violet, 'busts_in_silhouette', t('Communauté\nPartage et réagis', 'Community\nShare and react'), () => aller(3))),
        titre(t('Activité récente 🔥', 'Recent activity 🔥')),
        for (final p in posts.value.take(3))
          boite(ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(backgroundColor: violet, child: Text(p.auteur[0], style: st(18))),
              title: Text(p.auteur, style: st(14, nuit)),
              subtitle: Text('${p.texte}\n❤️ ${p.likes}   💬 ${p.com.length}'))),
      ]);

  Widget carte(Color c, String image, String nom, VoidCallback f) => Presse(
      onTap: f,
      child: Container(
          height: 180,
          width: double.infinity,
          decoration: neon(c),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            img(image, 82),
            const SizedBox(height: 8),
            Text(nom, textAlign: TextAlign.center, style: st(16)),
          ])));
}
