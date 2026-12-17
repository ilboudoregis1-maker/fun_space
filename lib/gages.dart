import 'langue.dart';

String l(String s) {
  final p = s.split('|');
  final x = p.length > 1 && langue.value == 'en' ? p[1] : p[0];
  return x.replaceFirst(RegExp(r'^[^A-Za-zÀ-ÿ0-9]+'), '');
}

List<String> g(String bloc) => bloc.trim().split('\n');

final gages = <String, List<String>>{
  '🤝 Ami|🤝 Friend': g('''
🎤|Chante ton refrain préféré|Sing your favourite chorus
🕺|Danse 1 minute|Dance for 1 minute
🍦|Offre une glace|Buy an ice cream
🤳|Selfie grimace ensemble|Silly face selfie together
😂|Fais-moi rire en 30 s|Make me laugh in 30 s
💬|Raconte ta plus grosse honte|Tell your most awkward moment
🎭|Imite-moi|Imitate me
🤝|Invente notre salut secret|Invent our secret handshake
💌|Dis ce que tu aimes chez moi|Say what you like about me
🍟|Partage ton goûter|Share your snack'''),
  '🎒 Camarade|🎒 Classmate': g('''
📚|Explique une leçon en 1 min|Explain a lesson in 1 min
🧑‍🏫|Imite un prof gentiment|Kindly imitate a teacher
✏️|Prête-moi un stylo avec style|Lend me a pen with style
🧠|Pose une question de culture|Ask a trivia question
🎨|Dessine-moi en 20 s|Draw me in 20 s
👏|Fais un compliment à voix haute|Give a compliment out loud
🔤|Cite 5 pays en 10 s|Name 5 countries in 10 s
🤸|Fais 5 sauts|Do 5 jumps
🎵|Fredonne, on devine|Hum it, we guess
🗣️|Parle en rimes 1 min|Speak in rhymes for 1 min'''),
  '🏠 Famille|🏠 Family': g('''
🤗|Fais un gros câlin|Give a big hug
🍲|Aide à préparer le repas|Help cook the meal
🧹|Fais une corvée à ma place|Do one chore for me
📖|Raconte un souvenir d’enfance|Share a childhood memory
💐|Dis merci pour une chose précise|Thank someone for something
📸|Photo de famille rigolote|Funny family photo
🥤|Sers à boire à tout le monde|Serve everyone a drink
🎲|Choisis le jeu du soir|Pick tonight’s game
💆|Massage des épaules 2 min|2 min shoulder massage
🎤|Chante avec un aîné|Sing with an elder'''),
  '❤️ Amour|❤️ Love': g('''
💋|Bisou sur le front|Kiss on the forehead
😘|Bisou sur la joue|Kiss on the cheek
💏|Embrasse-moi|Kiss me
🍽️|Tu m’invites à manger|Take me out to eat
🤗|Câlin de 2 minutes|2 minute hug
🌹|Fais une déclaration|Declare your love
💃|Un slow ensemble|A slow dance together
👀|Regarde-moi 1 min sans rire|1 min eye contact, no laughing
💌|Écris-moi un mot doux|Write me a sweet note
💆|Massage des mains 3 min|3 min hand massage
🌅|Planifie notre prochaine sortie|Plan our next date
🎶|Dédie-moi une chanson|Dedicate a song to me
🫂|Serre-moi fort en silence|Hold me tight in silence
👂|Murmure-moi un secret à l’oreille|Whisper a secret in my ear
💋|Un baiser lent de 10 secondes|A slow 10 second kiss
🕯️|Prépare une ambiance tamisée|Set a soft-lit mood
💆|Massage du dos 5 min|5 min back massage
🦶|Massage des pieds 3 min|3 min foot massage
😚|Un bisou dans le cou|A kiss on the neck
🤝|Main dans la main jusqu’au prochain tour|Hold hands until next turn
💭|Dis ce qui t’attire chez moi|Say what attracts you to me
🔥|Raconte notre baiser préféré|Tell our favourite kiss
🌙|Décris notre soirée en amoureux idéale|Describe our ideal night in
😍|Trois compliments les yeux dans les yeux|Three compliments, eyes locked
🤍|Confie-moi une peur|Share a fear with me
🧩|Qu’aimerais-tu qu’on fasse plus souvent ?|What should we do more often?
🥰|Quand as-tu su que tu m’aimais ?|When did you know you loved me?
💞|Ton geste tendre préféré, fais-le|Do your favourite tender gesture
👃|Dis quelle odeur te rappelle moi|Which scent reminds you of me?
🤲|Caresse mes cheveux 1 min|Stroke my hair for 1 min
😌|Front contre front, respirez 1 min|Forehead to forehead, breathe 1 min
🍫|Fais-moi goûter les yeux fermés|Feed me with my eyes closed
📸|Selfie amoureux|Lovebirds selfie
🎁|Promets une petite surprise|Promise a little surprise
🍳|Prépare-moi le petit-déjeuner|Make me breakfast
📖|Raconte notre rencontre comme un film|Tell how we met like a movie
🔮|Imagine nous dans 10 ans|Picture us in 10 years
🙏|Merci pour une chose précise|Thank me for one precise thing
🕊️|Pardonne-moi une petite chose|Forgive me one small thing
🎭|Imite-moi quand je boude|Imitate me sulking
🗺️|Notre voyage de rêve à deux|Our dream trip for two
🎵|Chante-moi quelques mots doux|Sing me something sweet
👗|Dis quelle tenue tu préfères sur moi|Which outfit do you like on me?
🤫|Une envie que tu n’as jamais dite|A wish you never told
💡|Invente un surnom tendre|Invent a tender nickname
⏳|10 minutes sans téléphone, rien que nous|10 minutes, no phones, just us
🛋️|Blottis-toi contre moi|Cuddle up to me
📝|Trois raisons de rester avec moi|Three reasons you stay with me
💐|Offre-moi une fleur ou dessine-la|Give or draw me a flower
❤️|Dis « je t’aime » de trois façons|Say “I love you” three ways'''),
  '💼 Collègue|💼 Colleague': g('''
☕|Offre un café|Buy a coffee
👏|Félicite un collègue|Praise a colleague
🗣️|Imite une réunion en 30 s|Act out a meeting in 30 s
💡|Propose une idée folle|Pitch a crazy idea
😄|Raconte une blague propre|Tell a clean joke
🪑|Range le bureau 2 min|Tidy up for 2 min
🎤|Présente ta journée en chantant|Sing about your day
🤝|Aide quelqu’un 10 min|Help someone for 10 min
🍪|Apporte un goûter demain|Bring snacks tomorrow
🧠|Devinette au groupe|Give the team a riddle'''),
  '🔥 Potes garçons|🔥 Guys': g('''
💪|10 pompes maintenant|10 push-ups now
🕶️|Marche comme un mannequin|Catwalk like a model
⚽|Commente un match imaginaire|Commentate a fake match
🦁|Cri de guerre|Battle cry
❓|Ton plus gros mensonge drôle ?|Funniest lie you told?
🍋|Croque un citron|Bite a lemon
📞|Chante à un pote au téléphone|Sing to a friend on the phone
🤖|Parle en robot 2 min|Talk like a robot for 2 min'''),
  '🔥 Potes filles|🔥 Girls': g('''
💃|Lance une chorégraphie|Start a dance routine
👑|Discours de Miss|Pageant speech
🎤|Concert de 30 s|30 s concert
💅|Compliment à chacune|Compliment each girl
❓|Ton crush de célébrité ?|Your celebrity crush?
🤳|Pose de magazine|Magazine pose
🎬|Rejoue une scène de série|Act a TV scene
🤫|Un secret amusant|A fun secret'''),
  '🔥 Potes mélangés|🔥 Mixed': g('''
❓|Pose une question à qui tu veux|Ask anyone a question
🎭|Mime à deux|Two-player mime
🏆|Bras de fer|Arm wrestling
🕺|Duo de danse|Dance duo
🗳️|Le groupe vote ton gage|The group picks your dare
😂|Premier qui rit perd|First to laugh loses
🎤|Battle de chant|Singing battle
👥|Décris quelqu’un, on devine|Describe someone, we guess'''),
  '🎉 Soirée|🎉 Party': g('''
🕺|Lance la danse|Start the dancing
📣|Porte un toast rigolo|Give a funny toast
🎧|Choisis la prochaine chanson|Pick the next song
🤡|Imite une star|Imitate a star
📱|Montre ta dernière photo drôle|Show your last funny photo
🙃|Parle à l’envers 30 s|Talk backwards for 30 s
🧊|Ne bouge plus pendant 30 s|Freeze for 30 s
🎙️|Fais le DJ 1 minute|Be the DJ for 1 minute
🐔|Danse de la poule|Do the chicken dance
🗺️|Raconte un voyage imaginaire|Tell an imaginary trip'''),
  '🌍 Burkina|🌍 Burkina': g('''
🗣️|Salue en mooré ou en dioula|Greet in Mooré or Dioula
🍲|Cite 3 plats burkinabè|Name 3 Burkinabè dishes
💃|Montre un pas de danse traditionnelle|Show a traditional dance step
🗺️|Cite 5 villes du Burkina|Name 5 towns in Burkina
📖|Raconte un conte|Tell a folk tale
🎵|Chante un air du pays|Sing a local tune
🧠|Dis un proverbe|Say a proverb
🥤|Décris le bissap comme une pub|Advertise bissap'''),
  'Vérité|Truth': g('''
-|Ta plus grande peur ?|Your biggest fear?
-|Ton dernier mensonge ?|Your last lie?
-|Qui admires-tu ici ?|Who do you admire here?
-|Un rêve secret ?|A secret dream?
-|Ta pire note ?|Your worst grade?
-|Un regret ?|A regret?
-|Ton défaut principal ?|Your main flaw?
-|Dernière fois que tu as pleuré de rire ?|Last time you cried laughing?
-|Ce que tu changerais chez toi ?|What would you change?
-|Ton meilleur souvenir ?|Your best memory?'''),
  'Action|Action': g('''
-|Imite une personne du groupe|Imitate someone here
-|Parle avec un accent|Speak with an accent
-|Fais un discours de 30 s|Give a 30 s speech
-|Danse sans musique|Dance without music
-|Mime un animal|Mime an animal
-|Chante l’alphabet à l’envers|Sing the alphabet backwards
-|Fais la météo comme à la télé|Present the weather
-|Marche au ralenti|Walk in slow motion
-|Invente une pub|Invent an advert
-|Tiens ton sérieux 30 s|Keep a straight face 30 s'''),
  'Oui ou Non|Yes or No': g('''
-|Oui|Yes
-|Non|No
-|Peut-être|Maybe
-|Absolument|Absolutely
-|Jamais|Never
-|Demain|Tomorrow
-|Relance|Spin again
-|Fonce|Go for it'''),
  'Repas|Food': g('''
-|Riz gras|Fat rice
-|Tô sauce gombo|Tô with okra sauce
-|Attiéké poisson|Attieke and fish
-|Poulet braisé|Grilled chicken
-|Benga|Benga (beans and rice)
-|Spaghetti|Spaghetti
-|Foutou|Foutou
-|Brochettes|Skewers
-|Salade|Salad
-|Haricots|Beans'''),
  'Sortie|Outing': g('''
-|Cinéma|Cinema
-|Match de foot|Football match
-|Balade en ville|Town walk
-|Soirée jeux|Games night
-|Glacier|Ice cream shop
-|Visite à la famille|Family visit
-|Pique-nique|Picnic
-|Marché artisanal|Craft market'''),
  'Sport|Sport': g('''
-|10 pompes|10 push-ups
-|20 squats|20 squats
-|30 s de gainage|30 s plank
-|15 abdos|15 sit-ups
-|Course sur place 1 min|Run in place 1 min
-|10 fentes|10 lunges
-|20 jumping jacks|20 jumping jacks
-|Étirements 1 min|Stretch 1 min'''),
  'Nombre|Number': g('''
-|1|1
-|2|2
-|3|3
-|4|4
-|5|5
-|6|6
-|7|7
-|8|8
-|9|9
-|10|10
-|11|11
-|12|12'''),
  'Qui commence ?|Who starts?': g('''
-|Le plus jeune|The youngest
-|Le plus âgé|The oldest
-|La personne à gauche|Person on the left
-|La personne à droite|Person on the right
-|Le dernier arrivé|Last to arrive
-|Celui qui a la roue|Whoever spins
-|Le plus grand|The tallest
-|Au choix du groupe|Group decides'''),
};

// Répertoire commun qui complète les roues de gages jusqu'à 50 cases
final reserve = g('''
👏|Applaudis tout le monde|Applaud everyone
🎤|Chante un refrain|Sing a chorus
🕺|Invente un pas de danse|Invent a dance move
🤳|Fais un selfie de groupe|Take a group selfie
😂|Raconte une blague|Tell a joke
🦁|Imite un animal|Imitate an animal
🎭|Mime un film|Mime a movie
🗣️|Dis un virelangue|Say a tongue twister
💬|Fais un compliment sincère|Give a sincere compliment
🧠|Pose une devinette|Ask a riddle
🤖|Parle comme un robot|Talk like a robot
🐢|Bouge au ralenti 30 s|Move in slow motion 30 s
📺|Présente le journal télé|Present the TV news
⚽|Commente un but imaginaire|Commentate a goal
🎨|Dessine quelqu’un en 30 s|Draw someone in 30 s
📖|Invente une histoire courte|Invent a short story
🔤|Cite 5 animaux en 10 s|Name 5 animals in 10 s
🌍|Cite 5 pays en 15 s|Name 5 countries in 15 s
🤸|Fais 10 sauts|Do 10 jumps
💪|Fais 5 pompes|Do 5 push-ups
🦩|Tiens sur un pied 30 s|Stand on one leg 30 s
🎩|Imite une célébrité|Imitate a celebrity
🛒|Vends un objet comme au marché|Sell an object like at the market
👑|Fais un discours de président|Give a presidential speech
🎬|Joue une scène dramatique|Act a dramatic scene
🤐|Reste muet un tour|Stay silent for one turn
🥁|Fais un rythme avec les mains|Clap a rhythm
🪞|Imite les gestes d’un joueur|Mirror a player
🧊|Fais la statue 20 s|Be a statue 20 s
🌦️|Donne la météo en chantant|Sing the weather
📞|Fais semblant d’un appel drôle|Fake a funny phone call
🙃|Dis ton nom à l’envers|Say your name backwards
🎯|Choisis le prochain gage|Choose the next dare
🤝|Serre la main à tout le monde|Shake everyone’s hand
💭|Raconte ton dernier rêve|Tell your last dream
🌟|Dis ta plus grande fierté|Share your proudest moment
🍲|Décris ton plat préféré|Describe your favourite dish
🚶|Défile comme un mannequin|Walk the catwalk
😐|Garde ton sérieux 30 s|Keep a straight face 30 s
🎶|Fredonne, on devine|Hum it, we guess
🗨️|Dis un proverbe|Say a proverb
🫶|Remercie un joueur|Thank a player''');
