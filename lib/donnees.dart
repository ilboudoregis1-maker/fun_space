import 'package:flutter/material.dart';
import 'theme.dart';

class Donnees {
  static final ValueNotifier<String> pseudo = ValueNotifier<String>('Toi');
  static final ValueNotifier<int> maj = ValueNotifier<int>(0);
  static int parties = 0;
  static final List<String> envoyees = [];
  static final List<Recue> recues = [
    Recue(banque[0]),
    Recue(banque[3]),
    Recue(banque[6]),
  ];
}

const List<List<String>> banque = [
  ["Ton plus grand fou rire ?", "Your biggest laughing fit?"],
  ["Ton plat préféré au monde ?", "Your favorite dish in the world?"],
  ["Quel est ton plus grand rêve ?", "What is your biggest dream?"],
  ["Qui est ton crush en secret ?", "Who is your secret crush?"],
  ["Ta plus grande honte ?", "Your most embarrassing moment?"],
  ["Quel super-pouvoir choisirais-tu ?", "Which superpower would you pick?"],
  ["Que penses-tu vraiment de moi ?", "What do you really think of me?"],
];

const List<String> catsFr = ['Fun', 'Amour', 'Soirée', 'Défi'];
const List<String> catsEn = ['Fun', 'Love', 'Party', 'Challenge'];

const List<List<List<String>>> idees = [
  [
    ["Lance un concours de grimaces en appel vidéo", "Start a funny-face contest on a video call"],
    ["Imitez chacun la voix d'un prof ou d'un voisin", "Everyone imitates a teacher or a neighbor"],
    ["Fais un quiz : qui connaît le mieux le groupe ?", "Run a quiz: who knows the group best?"],
    ["Crée un défi photo : le plus drôle gagne", "Create a photo challenge: funniest wins"],
    ["Invente un surnom rigolo pour chaque ami", "Invent a funny nickname for each friend"],
  ],
  [
    ["Envoie un compliment sincère à quelqu'un qui compte", "Send a sincere compliment to someone special"],
    ["Demande : quel est ton rêve le plus fou ?", "Ask: what is your craziest dream?"],
    ["Organise une soirée des 36 questions à deux", "Host a 36-questions evening for two"],
    ["Écris un petit mot doux anonyme", "Write a short anonymous love note"],
    ["Teste votre compatibilité dans la section Jeux", "Test your compatibility in the Games section"],
  ],
  [
    ["Soirée karaoké : chacun choisit la chanson d'un autre", "Karaoke night: everyone picks someone else's song"],
    ["Tournoi de jeux avec la roue du destin", "Game tournament with the wheel of fate"],
    ["Soirée à thème : tout le monde se déguise", "Theme party: everyone dresses up"],
    ["Défi cuisine : un plat avec les mêmes ingrédients", "Cooking challenge: one dish, same ingredients"],
    ["Nuit des histoires qui font peur", "Scary stories night"],
  ],
  [
    ["30 secondes pour faire rire le groupe", "30 seconds to make the group laugh"],
    ["Passe une journée sans dire euh", "Spend a day without saying um"],
    ["Écris à un ami perdu de vue", "Message a friend you lost touch with"],
    ["Danse 1 minute sans musique", "Dance for 1 minute without music"],
    ["Apprends 5 mots d'une langue et teste tes amis", "Learn 5 words of a language and test your friends"],
  ],
];
