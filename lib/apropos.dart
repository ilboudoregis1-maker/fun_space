import 'package:flutter/material.dart';
import 'commun.dart';

class PageAPropos extends StatelessWidget {
  const PageAPropos({super.key});

  Widget bloc(IconData ic, Color c, String nom, String texte) => boite(
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(ic, color: c, size: 30),
        const SizedBox(width: 14),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(nom, style: st(16, clair)),
          const SizedBox(height: 4),
          Text(texte, style: TextStyle(color: doux, height: 1.45)),
        ])),
      ]),
      c);

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(t('À propos', 'About'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
            padding: const EdgeInsets.all(28),
            decoration: neon(violet),
            child: Column(children: [
              const Flotte(Icon(Icons.rocket_launch_rounded, color: cyan, size: 80)),
              const SizedBox(height: 12),
              Text('FUN-SPACE', style: st(30).copyWith(letterSpacing: 4)),
              Text(t('Joue • Échange • Partage', 'Play • Chat • Share'), style: st(14, cyan)),
              const SizedBox(height: 6),
              Text(t('Créée par ILBOUDO Régis Canisius', 'Created by ILBOUDO Régis Canisius'), style: st(15, clair)),
              Text(t('Faite à la main', 'Handmade'), style: TextStyle(color: doux, fontSize: 12)),
              const SizedBox(height: 10),
              Text(t('Un espace pour s’amuser entre amis, en famille ou en couple, et pour garder ses pensées pour soi.', 'A space to have fun with friends, family or your partner, and to keep your thoughts to yourself.'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
            ])),
        titre(t('Ce que tu peux faire', 'What you can do')),
        bloc(Icons.casino_rounded, vert, t('La roue', 'The wheel'), t('Des roues par thème, jusqu’à 100 cases, personnalisables.', 'Themed wheels, up to 100 slices, customisable.')),
        bloc(Icons.compare_arrows_rounded, ambre, t('Tu préfères ?', 'Would you rather?'), t('Choisis, compare avec les votes des autres, joue en salle avec tes amis.', 'Pick, compare with other votes, play in a room with friends.')),
        bloc(Icons.forum_rounded, bleu, 'Questions', t('Partage un lien et reçois des réponses anonymes, même de personnes sans compte.', 'Share a link and get anonymous replies, even from people without an account.')),
        bloc(Icons.menu_book_rounded, violet, t('Mon journal intime', 'My private diary'), t('Protégé par un code, avec humeurs, photos et calendrier.', 'Protected by a code, with moods, photos and calendar.')),
        bloc(Icons.groups_rounded, rose, t('Communauté', 'Community'), t('Publie, aime et commente.', 'Post, like and comment.')),
        titre(t('Confidentialité', 'Privacy')),
        bloc(Icons.lock_rounded, vert, t('Tes données', 'Your data'), t('Ton pseudo, ta photo, tes publications et commentaires sont visibles par tous. Ton journal reste sur ton téléphone. Les réponses anonymes sont sans nom ; elles sont lues par l’auteur de la question et, pour la modération, par les administrateurs.', 'Your name, photo, posts and comments are public. Your diary stays on your phone. Anonymous replies carry no name; they are read by the question’s author and, for moderation, by administrators.')),
        titre(t('Règles', 'Rules')),
        bloc(Icons.favorite_rounded, rose, t('Respect', 'Respect'), t('Pas d’insultes ni de harcèlement. Tout gage peut être passé. Une réponse qui blesse peut être supprimée et la question fermée.', 'No insults or harassment. Any dare can be skipped. A hurtful reply can be deleted and the question closed.')),
        const SizedBox(height: 8),
        Center(child: Text('Version 3.2', style: TextStyle(color: doux))),
      ]));
}
