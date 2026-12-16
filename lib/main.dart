import 'dart:math';
import 'package:flutter/material.dart';

const bleu = Color(0xFF0B4DFF), vert = Color(0xFF12B76A), violet = Color(0xFF8B4DFF);

class Post {
  final String auteur, texte;
  int likes;
  bool aime = false;
  int? choix;
  final List<int>? votes;
  Post(this.auteur, this.texte, this.likes, [this.votes]);
}

final posts = <Post>[
  Post('Amina_Fun', 'Plutôt été ou hiver ? (Oui = été)', 120, [7, 5]),
  Post('Cool_Gamer', 'Un bon fou rire entre amis, c’est la vie ! 😄', 250),
];

void main() => runApp(MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(colorSchemeSeed: bleu, scaffoldBackgroundColor: const Color(0xFFF6F8FF)),
  home: const Appli(),
));

Widget pic(String e, double t) {
  const noms = {'🚀': 'rocket', '💬': 'speech_balloon', '🔥': 'fire', '🎲': 'game_die', '🎮': 'video_game', '👥': 'busts_in_silhouette', '🏆': 'trophy'};
  return Image.asset('img/${noms[e]}.png', width: t, height: t,
    errorBuilder: (_, __, ___) => Text(e, style: TextStyle(fontSize: t * .75)));
}

Widget auteur(String nom) => Row(children: [
  Container(width: 42, height: 42, alignment: Alignment.center,
    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [bleu, violet])),
    child: Text(nom[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18))),
  const SizedBox(width: 10),
  Text(nom, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
]);

Widget bloc(String emoji, String titre, String texte, Color c, VoidCallback action) => TweenAnimationBuilder<double>(
  tween: Tween(begin: .85, end: 1),
  duration: const Duration(milliseconds: 600),
  curve: Curves.easeOutBack,
  builder: (_, t, child) => Transform.scale(scale: t, child: child),
  child: Container(
    margin: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color.lerp(c, Colors.white, .3)!, c, Color.lerp(c, Colors.black, .15)!]),
      border: Border.all(color: Colors.white.withAlpha(120), width: 1.5),
      boxShadow: [BoxShadow(color: c.withAlpha(90), blurRadius: 18, offset: const Offset(0, 10))]),
    child: Material(type: MaterialType.transparency, child: InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: action,
      child: Padding(padding: const EdgeInsets.all(18), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(alignment: Alignment.centerRight, child: pic(emoji, 76)),
          Text(titre, style: const TextStyle(color: Colors.white, fontSize: 22, height: 1.15, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(texte, style: const TextStyle(color: Colors.white)),
        ])),
    )),
  ),
);

class Appli extends StatefulWidget {
  const Appli({super.key});
  @override
  State<Appli> createState() => _AppliState();
}

class _AppliState extends State<Appli> {
  int page = 0;
  String filtre = 'Tous';

  void ouvrir(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  void publier() {
    var texte = '';
    showDialog(context: context, builder: (d) => AlertDialog(
      title: const Text('Publier'),
      content: TextField(autofocus: true, onChanged: (v) => texte = v,
        decoration: const InputDecoration(hintText: 'Finis par ? pour un sondage')),
      actions: [FilledButton(onPressed: () {
        final t = texte.trim();
        if (t.isNotEmpty) {
          setState(() {
            posts.insert(0, Post('Moi', t, 0, t.endsWith('?') ? [0, 0] : null));
            page = 3;
            filtre = 'Tous';
          });
        }
        Navigator.pop(d);
      }, child: const Text('Envoyer'))],
    ));
  }

  Widget carte(Post p) {
    final total = p.votes == null ? 0 : p.votes![0] + p.votes![1];
    return Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        auteur(p.auteur),
        const SizedBox(height: 6),
        Text(p.texte),
        if (p.votes != null)
          for (final (i, nom) in ['Oui', 'Non'].indexed)
            InkWell(
              onTap: p.choix != null ? null : () => setState(() { p.choix = i; p.votes![i]++; }),
              child: Padding(padding: const EdgeInsets.only(top: 8), child: Stack(alignment: Alignment.center, children: [
                LinearProgressIndicator(value: total == 0 ? 0 : p.votes![i] / total, minHeight: 36, borderRadius: BorderRadius.circular(10)),
                Text('$nom  ${total == 0 ? 0 : (p.votes![i] * 100 / total).round()} %', style: const TextStyle(fontWeight: FontWeight.bold)),
              ])),
            ),
        Align(alignment: Alignment.centerLeft, child: TextButton.icon(
          onPressed: () => setState(() { p.aime = !p.aime; p.likes += p.aime ? 1 : -1; }),
          icon: Icon(p.aime ? Icons.favorite : Icons.favorite_border, color: Colors.red),
          label: Text('${p.likes}'),
        )),
      ],
    )));
  }

  Widget accueil() => ListView(padding: const EdgeInsets.all(12), children: [
    bloc('🚀', 'Bienvenue sur\nFUN-SPACE !', 'Joue • Échange • Partage', bleu, () => setState(() => page = 1)),
    IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: bloc('💬', 'Questions', 'Pose et réponds', const Color(0xFF1677FF),
        () => ouvrir(const Cartes('Questions', ['Ton super-pouvoir préféré ?', 'Ton plat préféré ?', 'Ton plus grand fou rire ?'])))),
      Expanded(child: bloc('🎲', 'Hasard !', 'Lance la roue', vert, () => setState(() => page = 1))),
    ])),
    IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: bloc('🏆', 'Défis', 'Ose !', const Color(0xFFFF6B35),
        () => ouvrir(const Cartes('Défis', ['Imite un animal', 'Fais un compliment', 'Chante 10 secondes'])))),
      Expanded(child: bloc('🎮', 'Morpion', 'Joue à deux', violet, () => ouvrir(const Morpion()))),
    ])),
    bloc('👥', 'Communauté', 'Partage, réagis, participe !', violet, () => setState(() => page = 3)),
    const Padding(padding: EdgeInsets.fromLTRB(8, 18, 8, 8),
      child: Text('Activité récente 🔥', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900))),
    for (final p in posts.take(2)) carte(p),
  ]);

  Widget fil() => ListView(padding: const EdgeInsets.all(12), children: [
    Wrap(spacing: 8, children: [
      for (final f in ['Tous', 'Sondages'])
        ChoiceChip(label: Text(f), selected: filtre == f, onSelected: (_) => setState(() => filtre = f)),
    ]),
    for (final p in posts)
      if (filtre == 'Tous' || p.votes != null) carte(p),
  ]);

  Widget profil() => ListView(padding: const EdgeInsets.all(16), children: [
    Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(colors: [bleu, violet])),
      child: Column(children: [
        const CircleAvatar(radius: 52, backgroundColor: Colors.white, child: Text('😎', style: TextStyle(fontSize: 56))),
        const SizedBox(height: 10),
        const Text('Mon profil', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          for (final (n, l) in [
            (posts.where((p) => p.auteur == 'Moi').length, 'Posts'),
            (posts.where((p) => p.aime).length, 'J’aime'),
            (posts.where((p) => p.choix != null).length, 'Votes'),
          ])
            Text('$n\n$l', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
      ]),
    ),
  ]);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(centerTitle: true, backgroundColor: Colors.white,
      title: const Text('★ FUN-SPACE', style: TextStyle(color: bleu, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic))),
    body: IndexedStack(index: page, children: [accueil(), const Roue(), const SizedBox(), fil(), profil()]),
    bottomNavigationBar: NavigationBar(
      backgroundColor: Colors.white,
      selectedIndex: page,
      onDestinationSelected: (i) => i == 2 ? publier() : setState(() => page = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'Accueil'),
        NavigationDestination(icon: Icon(Icons.sports_esports), label: 'Jouer'),
        NavigationDestination(icon: Icon(Icons.add_circle, size: 44, color: bleu), label: ''),
        NavigationDestination(icon: Icon(Icons.groups), label: 'Communauté'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
      ],
    ),
  );
}

class Roue extends StatefulWidget {
  const Roue({super.key});
  @override
  State<Roue> createState() => _RoueState();
}

class _RoueState extends State<Roue> {
  var options = ['Danser', 'Chanter', 'Glace', 'Défi', 'Film', 'Autre'];
  double tours = 0;
  String resultat = '';
  bool tourne = false;

  void lancer() {
    if (tourne) return;
    setState(() { tourne = true; resultat = ''; tours += 5 + Random().nextDouble(); });
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Roue du hasard 🎯', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    const Icon(Icons.arrow_drop_down, size: 48, color: bleu),
    Center(child: AnimatedRotation(
      turns: tours,
      duration: const Duration(seconds: 4),
      curve: Curves.easeOutCubic,
      onEnd: () => setState(() {
        tourne = false;
        resultat = options[(((1 - tours % 1) % 1) * options.length).floor()];
      }),
      child: CustomPaint(size: const Size(290, 290), painter: Secteurs(options)),
    )),
    Text(resultat.isEmpty ? ' ' : '🎉 $resultat !', textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
    FilledButton(onPressed: lancer, child: const Text('Lancer la roue 🎉')),
    TextField(
      decoration: const InputDecoration(hintText: 'Mes choix, séparés par des virgules'),
      onSubmitted: (v) {
        final o = v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        if (o.length > 1 && !tourne) setState(() { options = o; resultat = ''; });
      },
    ),
  ]);
}

class Secteurs extends CustomPainter {
  final List<String> options;
  Secteurs(this.options);
  @override
  void paint(Canvas canvas, Size s) {
    final a = 2 * pi / options.length, r = s.width / 2;
    canvas.translate(r, r);
    for (var i = 0; i < options.length; i++) {
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), -pi / 2 + i * a, a, true,
        Paint()..color = Colors.primaries[(i * 3) % Colors.primaries.length]);
      canvas.save();
      canvas.rotate((i + 0.5) * a);
      final t = TextPainter(textDirection: TextDirection.ltr,
        text: TextSpan(text: options[i], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))..layout(maxWidth: 80);
      t.paint(canvas, Offset(-t.width / 2, -r * 0.72));
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, 24, Paint()..color = Colors.white);
  }
  @override
  bool shouldRepaint(Secteurs old) => old.options != options;
}

class Cartes extends StatefulWidget {
  final String titre;
  final List<String> textes;
  const Cartes(this.titre, this.textes, {super.key});
  @override
  State<Cartes> createState() => _CartesState();
}

class _CartesState extends State<Cartes> {
  int i = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.titre)),
    body: Center(child: bloc('✨', widget.textes[i], 'Touche pour la suivante', bleu,
      () => setState(() => i = (i + 1) % widget.textes.length))),
  );
}

class Morpion extends StatefulWidget {
  const Morpion({super.key});
  @override
  State<Morpion> createState() => _MorpionState();
}

class _MorpionState extends State<Morpion> {
  var c = List.filled(9, '');
  var j = '❌';
  bool gagne(String x) => const [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]
    .any((l) => l.every((k) => c[k] == x));
  @override
  Widget build(BuildContext context) {
    final fin = gagne('❌') ? '❌ gagne !' : gagne('⭕') ? '⭕ gagne !' : !c.contains('') ? 'Égalité' : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Morpion')),
      body: Column(children: [
        Text(fin ?? 'Au tour de $j', style: const TextStyle(fontSize: 26)),
        GridView.count(shrinkWrap: true, crossAxisCount: 3, padding: const EdgeInsets.all(20), children: [
          for (var i = 0; i < 9; i++)
            GestureDetector(
              onTap: () {
                if (fin == null && c[i] == '') setState(() { c[i] = j; j = j == '❌' ? '⭕' : '❌'; });
              },
              child: Card(color: Colors.white, child: Center(child: Text(c[i], style: const TextStyle(fontSize: 40)))),
            ),
        ]),
        FilledButton(onPressed: () => setState(() => c = List.filled(9, '')), child: const Text('Rejouer')),
      ]),
    );
  }
}
