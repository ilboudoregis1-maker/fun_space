// Format : texte français|texte anglais
List<String> _g(String b) => b.trim().split('\n');

final questions = <String, List<String>>{
  '❤️ Amour|❤️ Love': _g('''
Quel est ton plus beau souvenir à deux ?|Your best memory as a couple?
C’est quoi un rendez-vous parfait ?|What is a perfect date?
Qu’est-ce qui te fait fondre ?|What melts your heart?
Crois-tu au coup de foudre ?|Do you believe in love at first sight?
La plus belle preuve d’amour ?|The greatest proof of love?
Ta chanson d’amour préférée ?|Your favourite love song?'''),
  '😀 Humour|😀 Humor': _g('''
Ta plus grosse honte ?|Your most awkward moment?
Ton plus grand fou rire ?|Your biggest laughing fit?
Ton talent le plus inutile ?|Your most useless talent?
Si tu étais un animal ?|If you were an animal?
La pire excuse que tu as donnée ?|Worst excuse you ever gave?
Ton surnom le plus drôle ?|Your funniest nickname?'''),
  '🎓 Avenir|🎓 Future': _g('''
Quel métier rêves-tu de faire ?|Your dream job?
Où te vois-tu dans 5 ans ?|Where are you in 5 years?
Quel pays veux-tu visiter ?|Which country do you want to visit?
Que ferais-tu avec un million ?|What would you do with a million?
Quelle compétence veux-tu apprendre ?|Which skill do you want to learn?
Qui t’inspire le plus ?|Who inspires you most?'''),
  '🎮 Loisirs|🎮 Hobbies': _g('''
Ton jeu préféré ?|Your favourite game?
Ton film à revoir sans fin ?|A film you could rewatch forever?
Foot : ton équipe ?|Football: your team?
Ta chanson du moment ?|Your song right now?
Ton plat préféré ?|Your favourite dish?
Ton super-pouvoir idéal ?|Your ideal superpower?'''),
};

final defis = _g('''
Imite un animal|Imitate an animal
Fais un compliment sincère|Give a sincere compliment
Chante 10 secondes|Sing for 10 seconds
Fais 10 sauts|Do 10 jumps
Cite 7 fruits|Name 7 fruits
Tiens sur un pied 30 s|Stand on one leg for 30 s
Compte à rebours depuis 20|Count down from 20
Dessine un chat les yeux fermés|Draw a cat eyes closed
Dis un virelangue 3 fois|Say a tongue twister 3 times
Mime un métier|Mime a job
Fais 10 squats|Do 10 squats
Invente un slogan pour un ami|Make a slogan for a friend''');

class Quiz {
  final String q;
  final List<String> choix; // le premier est la bonne réponse
  const Quiz(this.q, this.choix);
}

const quiz = [
  Quiz('Capitale du Burkina Faso ?|Capital of Burkina Faso?', ['Ouagadougou', 'Bobo-Dioulasso', 'Koudougou']),
  Quiz('Jours dans une année bissextile ?|Days in a leap year?', ['366', '365', '364']),
  Quiz('Planète la plus proche du Soleil ?|Closest planet to the Sun?', ['Mercure|Mercury', 'Vénus|Venus', 'Mars']),
  Quiz('Plus grand océan ?|Largest ocean?', ['Pacifique|Pacific', 'Atlantique|Atlantic', 'Indien|Indian']),
  Quiz('Combien font 7 × 8 ?|What is 7 × 8?', ['56', '54', '64']),
  Quiz('Formule de l’eau ?|Formula of water?', ['H₂O', 'CO₂', 'O₂']),
  Quiz('Joueurs d’une équipe de foot sur le terrain ?|Football players per team on the pitch?', ['11', '10', '12']),
  Quiz('Plus haut sommet du monde ?|Highest mountain on Earth?', ['Everest', 'Kilimandjaro|Kilimanjaro', 'Mont Blanc']),
  Quiz('Monnaie du Burkina Faso ?|Currency of Burkina Faso?', ['Franc CFA|CFA franc', 'Cedi', 'Naira']),
  Quiz('Animal terrestre le plus rapide ?|Fastest land animal?', ['Guépard|Cheetah', 'Lion', 'Cheval|Horse']),
  Quiz('Combien de côtés a un hexagone ?|How many sides has a hexagon?', ['6', '5', '8']),
  Quiz('Gaz que les plantes absorbent ?|Gas absorbed by plants?', ['CO₂', 'Azote|Nitrogen', 'Hélium|Helium']),
  Quiz('Fleuve qui traverse l’Égypte ?|River crossing Egypt?', ['Nil|Nile', 'Niger', 'Congo']),
  Quiz('Que veut dire « Burkina Faso » ?|Meaning of “Burkina Faso”?', ['Pays des hommes intègres|Land of upright people', 'Pays du soleil|Land of the sun', 'Terre des rivières|Land of rivers']),
];

final preferences = _g('''
Voler|Fly~Être invisible|Be invisible
Plage|Beach~Montagne|Mountains
Riche|Rich~Célèbre|Famous
Passé|Past~Futur|Future
Foot|Football~Basket|Basketball
Matin|Morning~Nuit|Night
Riz gras|Fat rice~Tô
Sans téléphone|No phone~Sans musique|No music
Lire les pensées|Read minds~Parler toutes les langues|Speak every language
Chanter|Sing~Danser|Dance''');
