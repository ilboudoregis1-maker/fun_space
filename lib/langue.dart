import 'dart:ui';
import 'package:flutter/material.dart' as m;

final anglais = m.ValueNotifier(PlatformDispatcher.instance.locale.languageCode == 'en');

const mots = {
  'Accueil': 'Home', 'Roue': 'Wheel', 'Publier': 'Post', 'Communauté': 'Community', 'Profil': 'Profile',
  'Bienvenue sur\nFUN-SPACE !\nJoue • Partage': 'Welcome to\nFUN-SPACE!\nPlay • Share',
  'Pose et réponds': 'Ask and answer', 'Hasard !': 'Lucky spin!', 'Lance la roue': 'Spin the wheel',
  'Défis': 'Challenges', 'Ose !': 'Dare!', 'Morpion': 'Tic-tac-toe', 'Joue à deux': 'Two players',
  'Partage, réagis, participe !': 'Share, react, join in!', 'Activité récente 🔥': 'Recent activity 🔥',
  'Roue du hasard 🎯': 'Lucky wheel 🎯', 'Ça tourne…': 'Spinning…', 'À toi de jouer !': 'Your turn!',
  'Mes choix, séparés par des virgules': 'My choices, separated by commas',
  'Danser': 'Dance', 'Chanter': 'Sing', 'Glace': 'Ice cream', 'Défi': 'Dare', 'Film': 'Movie', 'Autre': 'Other',
  'Tous': 'All', 'Sondages': 'Polls', 'Oui': 'Yes', 'Non': 'No', 'Envoyer': 'Send', 'Rejouer': 'Play again', 'Égalité': 'Draw',
  'Finis par ? pour un sondage': 'End with ? to make a poll',
  'Plutôt été ou hiver ? (Oui = été)': 'Summer or winter? (Yes = summer)',
  'Un bon fou rire entre amis, c’est la vie ! 😄': 'A good laugh with friends, that’s life! 😄',
  'Ton super-pouvoir préféré ?': 'Your favourite superpower?', 'Ton plat préféré ?': 'Your favourite dish?',
  'Ton plus grand fou rire ?': 'Your biggest laugh ever?', 'Où partirais-tu demain ?': 'Where would you go tomorrow?',
  'Ta chanson du moment ?': 'Your song right now?', 'Questions': 'Questions',
  'Imite un animal': 'Imitate an animal', 'Fais un compliment': 'Give a compliment', 'Chante 10 secondes': 'Sing for 10 seconds', 'Fais 10 sauts': 'Do 10 jumps',
  'Écris ta réponse': 'Write your answer', 'Sois le premier à répondre !': 'Be the first to answer!',
  'Relever': 'Start', 'J’ai réussi !': 'I did it!', 'Réussi ✅': 'Done ✅', 'Mes publications': 'My posts',
  'Mon pseudo': 'My nickname', 'English': 'English',
};

String tr(String s) {
  if (!anglais.value) return s;
  if (mots[s] != null) return mots[s]!;
  return s.replaceAll('Au tour de', 'Turn:').replaceAll('gagne !', 'wins!').replaceAll('réponses', 'answers')
    .replaceAll('commentaires', 'comments').replaceAll('Niveau', 'Level')
    .replaceAllMapped(m.RegExp(r'🎉 (.+) !'), (x) => '🎉 ${mots[x[1]] ?? x[1]}!');
}

class Text extends m.StatelessWidget {
  final String data;
  final m.TextStyle? style;
  final m.TextAlign? textAlign;
  final int? maxLines;
  const Text(this.data, {this.style, this.textAlign, this.maxLines, super.key});
  @override
  m.Widget build(m.BuildContext context) => m.ValueListenableBuilder(valueListenable: anglais,
    builder: (_, __, ___) => m.Text(tr(data), style: style, textAlign: textAlign, maxLines: maxLines));
}

class BoutonLangue extends m.StatelessWidget {
  const BoutonLangue({super.key});
  @override
  m.Widget build(m.BuildContext context) => m.ValueListenableBuilder(valueListenable: anglais,
    builder: (_, en, __) => m.TextButton(onPressed: () => anglais.value = !en, child: m.Text(en ? 'FR' : 'EN')));
}
