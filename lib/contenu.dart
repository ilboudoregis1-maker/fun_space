// Format : texte français|texte anglais
List<String> _g(String b) => b.trim().split('\n');

final questions = <String, List<String>>{
  ' Amour| Love': _g('''
Quel est ton plus beau souvenir à deux ?|Your best memory as a couple?
C’est quoi un rendez-vous parfait ?|What is a perfect date?
Qu’est-ce qui te fait fondre ?|What melts your heart?
Crois-tu au coup de foudre ?|Do you believe in love at first sight?
La plus belle preuve d’amour ?|The greatest proof of love?
Ta chanson d’amour préférée ?|Your favourite love song?'''),
  ' Humour| Humor': _g('''
Ta plus grosse honte ?|Your most awkward moment?
Ton plus grand fou rire ?|Your biggest laughing fit?
Ton talent le plus inutile ?|Your most useless talent?
Si tu étais un animal ?|If you were an animal?
La pire excuse que tu as donnée ?|Worst excuse you ever gave?
Ton surnom le plus drôle ?|Your funniest nickname?'''),
  ' Avenir| Future': _g('''
Quel métier rêves-tu de faire ?|Your dream job?
Où te vois-tu dans 5 ans ?|Where are you in 5 years?
Quel pays veux-tu visiter ?|Which country do you want to visit?
Que ferais-tu avec un million ?|What would you do with a million?
Quelle compétence veux-tu apprendre ?|Which skill do you want to learn?
Qui t’inspire le plus ?|Who inspires you most?'''),
  ' Loisirs| Hobbies': _g('''
Ton jeu préféré ?|Your favourite game?
Ton film à revoir sans fin ?|A film you could rewatch forever?
Foot : ton équipe ?|Football: your team?
Ta chanson du moment ?|Your song right now?
Ton plat préféré ?|Your favourite dish?
Ton super-pouvoir idéal ?|Your ideal superpower?'''),
};

class Defi {
  final String genre, texte;
  final int secondes, points;
  const Defi(this.genre, this.secondes, this.points, this.texte);
}

const defis = [
  Defi('Physique|Physical', 30, 15, 'Fais 10 sauts|Do 10 jumps'),
  Defi('Physique|Physical', 45, 20, 'Fais 10 squats|Do 10 squats'),
  Defi('Physique|Physical', 40, 25, 'Tiens sur un pied 30 secondes|Stand on one leg for 30 seconds'),
  Defi('Physique|Physical', 60, 30, 'Fais 15 pompes|Do 15 push-ups'),
  Defi('Physique|Physical', 60, 35, 'Tiens la planche 45 secondes|Hold a plank for 45 seconds'),
  Defi('Cerveau|Brain', 20, 15, 'Cite 7 fruits|Name 7 fruits'),
  Defi('Cerveau|Brain', 30, 20, 'Compte à rebours de 30 par 3|Count down from 30 by 3'),
  Defi('Cerveau|Brain', 30, 20, 'Cite 10 pays d’Afrique|Name 10 African countries'),
  Defi('Cerveau|Brain', 20, 25, 'Épelle « développement » à l’envers|Spell “development” backwards'),
  Defi('Cerveau|Brain', 45, 30, 'Trouve 10 mots qui commencent par B|Find 10 words starting with B'),
  Defi('Créatif|Creative', 30, 15, 'Mime un métier|Mime a job'),
  Defi('Créatif|Creative', 30, 20, 'Dessine un chat les yeux fermés|Draw a cat with eyes closed'),
  Defi('Créatif|Creative', 60, 25, 'Invente un slogan pour un ami|Make a slogan for a friend'),
  Defi('Créatif|Creative', 60, 30, 'Improvise 4 vers qui riment|Improvise 4 rhyming lines'),
  Defi('Créatif|Creative', 45, 20, 'Chante 20 secondes|Sing for 20 seconds'),
  Defi('Social|Social', 30, 15, 'Fais un compliment sincère|Give a sincere compliment'),
  Defi('Social|Social', 60, 20, 'Fais rire quelqu’un|Make someone laugh'),
  Defi('Social|Social', 60, 25, 'Raconte une anecdote captivante|Tell a gripping story'),
  Defi('Social|Social', 45, 20, 'Remercie quelqu’un pour une chose précise|Thank someone for something specific'),
  Defi('Social|Social', 90, 35, 'Envoie un message gentil à un proche|Send a kind message to someone close'),
];
