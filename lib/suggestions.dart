import 'package:flutter/material.dart';
import 'commun.dart';
import 'gages.dart';
import 'stock.dart';

const _d = <String, List<String>>{
  'Famille': ['Ton plus beau souvenir avec nous ?|Quelle règle de la maison changerais-tu ?|Qui cuisine le mieux ici ?|Quelle bêtise n’as-tu jamais avouée ?|De quel parent tiens-tu le plus ?|Ton rêve pour la famille ?|Qu’admires-tu chez ton voisin de table ?|Ta plus grosse peur d’enfant ?|Quel plat te rappelle la maison ?|À qui dois-tu un merci ?', 'Imite un membre de la famille|Fais un compliment à chacun|Raconte une histoire des anciens|Chante la chanson de ton enfance|Sers à boire à tout le monde|Fais un câlin à qui tu veux|Danse avec le plus âgé|Mime un métier|Dis merci à quelqu’un pour une chose précise|Fais rire le plus sérieux', 'Un grand repas/une sortie|La cuisine de maman/celle de papa|Vivre au village/en ville|Être l’aîné/le benjamin|Des vacances en famille/un cadeau|Faire la vaisselle/le ménage'],
  'Amis': ['Ton moment le plus gênant ?|Quel secret peux-tu enfin dire ?|Qui ici appellerais-tu à 3 h du matin ?|Ton pire mensonge ?|Quelle première impression as-tu eue de moi ?|Qui ici deviendra riche ?|Qu’envies-tu chez un ami ici ?|Ta dernière grosse honte ?|As-tu déjà oublié un anniversaire important ?|Quel défaut assumes-tu ?', 'Imite un ami du groupe|Montre ta dernière photo, si tu veux|Parle comme un journaliste 1 min|Invente un surnom à chacun|Danse sans musique 20 s|Envoie un message gentil à un ami absent|Fais 10 squats|Raconte une blague nulle|Vends ta chaussure comme un trésor|Laisse le groupe choisir ta pose photo', 'Amis drôles/amis fidèles|Soirée dehors/soirée à la maison|Lire les pensées/être invisible|Un million seul/100 000 chacun|Ne plus mentir/ne plus garder de secret|Foot/musique'],
  'Amour': ['Quand as-tu su que je te plaisais ?|Quel geste de moi te fait fondre ?|Où préfères-tu être embrassé(e) ?|Quelle tenue de moi te trouble ?|Ton rendez-vous rêvé avec moi ?|Qu’aimerais-tu que je fasse plus souvent ?|Ton plus beau souvenir de nous ?|Qu’est-ce qui te rend jaloux ?|À quoi penses-tu quand je te manque ?|Quel petit fantasme romantique as-tu ?', 'Embrasse-moi comme la première fois|Masse-moi les épaules 2 min|Murmure-moi un compliment à l’oreille|Dépose un baiser dans le cou 😏|Danse un slow collé avec moi|Regarde-moi dans les yeux 1 min sans rire|Fais-moi deviner où sera ton prochain baiser|Fais-moi goûter quelque chose les yeux fermés|Écris un mot doux sur mon dos avec ton doigt|Séduis-moi comme si on venait de se rencontrer', 'Un long baiser/un long câlin|Un massage/un dîner aux chandelles|Baiser dans le cou/sur le front|Slow à la maison/balade de nuit|Surprendre/être surpris|Des mots doux/des gestes tendres'],
  'Collègues': ['Ton pire jour au travail ?|Quelle réunion aurais-tu pu éviter ?|Ton métier de rêve ?|Qu’admires-tu chez un collègue ici ?|Qu’est-ce qui te motive vraiment ?|Ta plus grosse erreur drôle au travail ?|Quelle tâche détestes-tu ?|Qui ici ferait un bon chef ?|Que changerais-tu au bureau ?|Ton astuce secrète pour tenir ?', 'Imite une réunion qui s’éternise|Présente ton voisin comme une star|Fais un discours de 30 s|Invente un slogan d’équipe|Mime ton poste|Offre de l’eau à quelqu’un|Cite une qualité de chacun|Annonce la pause comme à l’aéroport|Propose une sortie d’équipe|Fais un salut exagéré', 'Plus de salaire/plus de congés|Travail à la maison/au bureau|Être chef/être expert|Commencer tôt/finir tard|Une prime/une promotion|Pause longue/départ tôt'],
  'Proches': ['As-tu déjà eu un faible pour quelqu’un ici ?|Qu’est-ce qui te plaît chez une fille ou un garçon ?|Qui ici a le plus beau sourire ?|Ton premier crush ?|As-tu déjà rêvé d’embrasser un ami ?|Quelle qualité te ferait craquer ?|Ami(e) ou plus : as-tu déjà hésité ?|Quel compliment rêves-tu d’entendre ?|Ton dernier baiser, c’était comment ?|Qui ici appellerais-tu un soir de blues ?', 'Fais un bisou sur la joue à qui est d’accord|Embrasse la main de ton voisin, s’il veut bien|Regarde quelqu’un dans les yeux 30 s|Fais ta meilleure phrase de drague|Danse un slow avec un volontaire|Complimente le charme de quelqu’un|Envoie un clin d’œil et tiens sans rire|Fais un câlin de 10 s à un volontaire|Bisou au choix, joue ou front, si vous êtes d’accord|Dis qui ferait le couple le plus mignon', 'Un bisou/un long câlin|Ami pour toujours/tenter l’amour|Être dragué(e)/faire le premier pas|Un message doux/un appel de nuit|Humour/beauté|Secret gardé/aveu'],
};
const nomsSection = {'Amour': 'Couple', 'Proches': 'Amis proches'};

List<String> suggestions(String cle) {
  final i = cle.indexOf(' ');
  if (i < 0) return [];
  final d = _d[cle.substring(i + 1)];
  if (d == null) return [];
  return d[cle.startsWith('Vérité') ? 0 : 1].split('|');
}

List<String> prefereSuggere(String s) => [for (final x in _d[s]?[2].split('|') ?? <String>[]) '${x.replaceFirst('/', '~')}~'];

void ajouterRoues() {
  for (final e in _d.entries) {
    final n = '⭐ ${nomsSection[e.key] ?? e.key}';
    gages['$n|$n'] = [for (final x in e.value[1].split('|')) '-|$x|$x'];
  }
}

/// Les sections Couple et Amis proches sont réservées aux adultes.
Future<bool> autorise(BuildContext c, String s) async {
  if ((s != 'Amour' && s != 'Proches') || (memoire.getBool('majeur') ?? false)) return true;
  final ok = await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(title: const Text('Réservé aux adultes'), content: const Text('Tous les joueurs ont-ils 18 ans ou plus ? Chacun peut passer un gage.'), actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Non')),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Oui')),
          ]));
  if (ok == true) await memoire.setBool('majeur', true);
  return ok == true;
}
