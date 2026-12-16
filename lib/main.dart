import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

final hasard = Random();
int score = 0;
final posts = <(String, int)>[('Bienvenue sur FUN-SPACE ! 🎉', 3)];
final sondages = <(String, List<int>)>[('Pizza ce soir ?', [4, 2])];

void main() => runApp(MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(brightness: Brightness.dark, colorSchemeSeed: const Color(0xFF00E5FF)),
  home: const Accueil(),
));

class Espace extends StatefulWidget {
  final Widget child;
  const Espace({required this.child, super.key});
  @override
  State<Espace> createState() => _EspaceState();
}

class _EspaceState extends State<Espace> with SingleTickerProviderStateMixin {
  late final anim = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(gradient: LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF070B24), Color(0xFF24105C), Color(0xFF05324A)])),
    child: CustomPaint(painter: Etoiles(anim), child: widget.child),
  );
}

class Etoiles extends CustomPainter {
  final Animation<double> a;
  Etoiles(this.a) : super(repaint: a);
  @override
  void paint(Canvas canvas, Size s) {
    final r = Random(7);
    for (var i = 0; i < 80; i++) {
      final x = r.nextDouble() * s.width;
      final y = (r.nextDouble() + a.value) % 1 * s.height;
      canvas.drawCircle(Offset(x, y), r.nextDouble() * 1.8, Paint()..color = Colors.white60);
    }
  }
  @override
  bool shouldRepaint(Etoiles old) => false;
}

class Accueil extends StatefulWidget {
  const Accueil({super.key});
  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  Widget tuile(IconData icone, String nom, Color c, Widget ecran) => Container(
    height: 150,
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: c, width: 1.5),
      gradient: LinearGradient(colors: [c.withAlpha(130), c.withAlpha(20)]),
      boxShadow: [BoxShadow(color: c.withAlpha(60), blurRadius: 22)]),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => ecran));
          setState(() {});
        },
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Icon(icone, size: 56),
          Text(nom, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        ]),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Espace(child: Scaffold(
    backgroundColor: Colors.transparent,
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('FUN-SPACE', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: Color(0xFF00E5FF))),
      Text('Ton score : $score'),
      const SizedBox(height: 20),
      tuile(Icons.casino, 'Tirage', const Color(0xFF00E5FF), const Tirage()),
      tuile(Icons.sports_esports, 'Jeux', const Color(0xFFB44CFF), const Morpion()),
      tuile(Icons.local_fire_department, 'Défis', const Color(0xFFFF6B35), const Cartes('Défis', Color(0xFF8A2E0F), ['Imite un animal', 'Fais un compliment', 'Raconte une blague'], defi: true)),
      tuile(Icons.quiz, 'Questions', const Color(0xFF3D8BFF), const Cartes('Questions', Color(0xFF163A75), ['Ton plus beau souvenir ?', 'Quel super-pouvoir ?', 'Ton plus grand fou rire ?'])),
      tuile(Icons.poll, 'Sondages', const Color(0xFFFF4FD8), const Sondages()),
      tuile(Icons.forum, 'Communauté', const Color(0xFF38E8A0), const Communaute()),
    ])),
  ));
}

Widget page(String titre, Color c, Widget corps, [int fete = 0]) => Espace(child: Scaffold(
  backgroundColor: Colors.transparent,
  appBar: AppBar(title: Text(titre), backgroundColor: Colors.transparent),
  body: Stack(fit: StackFit.expand, children: [
    Padding(padding: const EdgeInsets.all(20), child: corps),
    if (fete > 0) IgnorePointer(child: TweenAnimationBuilder<double>(
      key: ValueKey(fete),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(seconds: 2),
      builder: (_, t, __) => CustomPaint(painter: Confettis(t, fete)),
    )),
  ]),
));

class Confettis extends CustomPainter {
  final double t;
  final int graine;
  Confettis(this.t, this.graine);
  @override
  void paint(Canvas canvas, Size s) {
    if (t >= 1) return;
    final r = Random(graine);
    for (var i = 0; i < 120; i++) {
      final x = r.nextDouble() * s.width;
      final y = t * s.height * (0.6 + r.nextDouble()) - r.nextDouble() * 200;
      canvas.drawCircle(Offset(x, y), 3 + r.nextDouble() * 4,
          Paint()..color = Colors.primaries[r.nextInt(Colors.primaries.length)]);
    }
  }

  @override
  bool shouldRepaint(Confettis old) => old.t != t;
}

class Cartes extends StatefulWidget {
  final String titre;
  final Color couleur;
  final List<String> textes;
  final bool defi;
  const Cartes(this.titre, this.couleur, this.textes, {this.defi = false, super.key});
  @override
  State<Cartes> createState() => _CartesState();
}

class _CartesState extends State<Cartes> {
  int i = 0, fete = 0;
  void suivant() => setState(() => i = (i + 1 + hasard.nextInt(widget.textes.length - 1)) % widget.textes.length);
  @override
  Widget build(BuildContext context) => page(
        widget.titre,
        widget.couleur,
        Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
            child: Card(
              key: ValueKey(i),
              color: widget.couleur,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(widget.textes[i], textAlign: TextAlign.center, style: const TextStyle(fontSize: 26)),
              ),
            ),
          ),
          const SizedBox(height: 32),
          if (widget.defi) ...[
            FilledButton(
              onPressed: () {
                score++;
                fete++;
                suivant();
              },
              child: const Text('Défi réussi !'),
            ),
            Text('Score : $score'),
          ],
          TextButton(onPressed: suivant, child: const Text('Suivant')),
        ]),
        fete,
      );
}

class Tirage extends StatefulWidget {
  const Tirage({super.key});
  @override
  State<Tirage> createState() => _TirageState();
}

class _TirageState extends State<Tirage> {
  final champ = TextEditingController(text: 'Awa, Marc, Lina, Paul');
  String resultat = '?';
  int fete = 0;
  Timer? timer;

  void lancer() {
    final noms = champ.text.split(',').map((n) => n.trim()).where((n) => n.isNotEmpty).toList();
    if (noms.isEmpty || (timer?.isActive ?? false)) return;
    var tours = 0;
    timer = Timer.periodic(const Duration(milliseconds: 90), (t) {
      setState(() {
        resultat = noms[hasard.nextInt(noms.length)];
        if (++tours == 25) {
          t.cancel();
          fete++;
        }
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    champ.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => page(
        'Tirage au sort',
        Colors.teal,
        ListView(children: [
          TextField(controller: champ, decoration: const InputDecoration(labelText: 'Noms séparés par des virgules')),
          const SizedBox(height: 60),
          Text(resultat, textAlign: TextAlign.center, style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 60),
          FilledButton(onPressed: lancer, child: const Text('Tirer au sort')),
        ]),
        fete,
      );
}

class Morpion extends StatefulWidget {
  const Morpion({super.key});
  @override
  State<Morpion> createState() => _MorpionState();
}

class _MorpionState extends State<Morpion> {
  var cases = List.filled(9, '');
  var joueur = '❌';
  String? gagnant;
  int fete = 0;

  void jouer(int i) {
    if (cases[i] != '' || gagnant != null) return;
    setState(() {
      cases[i] = joueur;
      const lignes = [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]];
      if (lignes.any((l) => l.every((c) => cases[c] == joueur))) {
        gagnant = joueur;
        fete++;
      }
      joueur = joueur == '❌' ? '⭕' : '❌';
    });
  }

  @override
  Widget build(BuildContext context) => page(
        'Morpion à deux',
        Colors.purple,
        Column(children: [
          Text(gagnant != null ? '$gagnant gagne !' : cases.contains('') ? 'Au tour de $joueur' : 'Égalité', style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            children: [
              for (var i = 0; i < 9; i++)
                GestureDetector(
                  onTap: () => jouer(i),
                  child: Card(child: Center(child: Text(cases[i], style: const TextStyle(fontSize: 44)))),
                ),
            ],
          ),
          FilledButton(
            onPressed: () => setState(() {
              cases = List.filled(9, '');
              gagnant = null;
            }),
            child: const Text('Rejouer'),
          ),
        ]),
        fete,
      );
}

Widget saisie(TextEditingController c, String aide, VoidCallback envoyer) => TextField(
      controller: c,
      onSubmitted: (_) => envoyer(),
      decoration: InputDecoration(
          hintText: aide, suffixIcon: IconButton(icon: const Icon(Icons.send), onPressed: envoyer)),
    );

class Sondages extends StatefulWidget {
  const Sondages({super.key});
  @override
  State<Sondages> createState() => _SondagesState();
}

class _SondagesState extends State<Sondages> {
  final champ = TextEditingController();
  void creer() {
    if (champ.text.trim().isEmpty) return;
    setState(() => sondages.insert(0, (champ.text.trim(), [0, 0])));
    champ.clear();
  }

  @override
  Widget build(BuildContext context) => page(
        'Sondages',
        Colors.pink,
        ListView(children: [
          saisie(champ, 'Pose une question oui / non', creer),
          for (final s in sondages)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Text(s.$1, style: const TextStyle(fontSize: 20)),
                  for (final (i, choix) in ['Oui', 'Non'].indexed)
                    TextButton(
                      onPressed: () => setState(() => s.$2[i]++),
                      child: Text('$choix : ${s.$2[i]} vote(s)'),
                    ),
                ]),
              ),
            ),
        ]),
      );
}

class Communaute extends StatefulWidget {
  const Communaute({super.key});
  @override
  State<Communaute> createState() => _CommunauteState();
}

class _CommunauteState extends State<Communaute> {
  final champ = TextEditingController();
  void publier() {
    if (champ.text.trim().isEmpty) return;
    setState(() => posts.insert(0, (champ.text.trim(), 0)));
    champ.clear();
  }

  @override
  Widget build(BuildContext context) => page(
        'Communauté',
        Colors.indigo,
        ListView(children: [
          saisie(champ, 'Partage quelque chose', publier),
          for (final (i, p) in posts.indexed)
            Card(
              child: ListTile(
                title: Text(p.$1),
                trailing: TextButton(
                  onPressed: () => setState(() => posts[i] = (p.$1, p.$2 + 1)),
                  child: Text('❤️ ${p.$2}'),
                ),
              ),
            ),
        ]),
      );
}
