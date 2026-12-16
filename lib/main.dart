import 'dart:math';
import 'package:flutter/material.dart' hide Text;
import 'langue.dart';
import 'sections.dart';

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
          Align(alignment: Alignment.centerRight, child: Flottant(pic(emoji, 76))),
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
        decoration: InputDecoration(hintText: tr('Finis par ? pour un sondage'))),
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
                jauge(total == 0 ? 0 : p.votes![i] / total, p.choix == i),
                Text('$nom  ${total == 0 ? 0 : (p.votes![i] * 100 / total).round()} %', style: const TextStyle(fontWeight: FontWeight.bold)),
              ])),
            ),
        Align(alignment: Alignment.centerLeft, child: TextButton.icon(
          onPressed: () => setState(() { p.aime = !p.aime; p.likes += p.aime ? 1 : -1; }),
          icon: Icon(p.aime ? Icons.favorite : Icons.favorite_border, color: Colors.red),
          label: Text('${p.likes}'),
        )),
        TextButton.icon(onPressed: () => ouvrir(Discussion(p.texte)), icon: const Icon(Icons.chat_bubble_outline), label: Text('${fils[p.texte]?.length ?? 0} commentaires')),
      ],
    )));
  }

  Widget accueil() => ListView(padding: const EdgeInsets.all(14), children: [
    entree(0, Container(
      height: 190,
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(colors: [Color(0xFF0636C9), Color(0xFF2F8CFF)]),
        boxShadow: const [BoxShadow(color: Color(0x660B4DFF), blurRadius: 24, offset: Offset(0, 12))]),
      child: Row(children: [
        const Expanded(child: Text('Bienvenue sur\nFUN-SPACE !\nJoue • Partage',
          style: TextStyle(color: Colors.white, fontSize: 23, height: 1.4, fontWeight: FontWeight.w900))),
        Flottant(pic('🚀', 115)),
      ]),
    )),
    entree(1, IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: bloc('💬', 'Questions', 'Pose et réponds', const Color(0xFF1677FF),
        () => ouvrir(const Questions()))),
      Expanded(child: bloc('🎲', 'Hasard !', 'Lance la roue', vert, () => setState(() => page = 1))),
    ]))),
    entree(2, IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: bloc('🏆', 'Défis', 'Ose !', const Color(0xFFFF6B35),
        () => ouvrir(const Defis()))),
      Expanded(child: bloc('🎮', 'Morpion', 'Joue à deux', violet, () => ouvrir(const Morpion()))),
    ]))),
    entree(3, bloc('👥', 'Communauté', 'Partage, réagis, participe !', violet, () => setState(() => page = 3))),
    const Padding(padding: EdgeInsets.fromLTRB(8, 18, 8, 8),
      child: Text('Activité récente 🔥', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900))),
    for (final p in posts.take(2)) entree(4, carte(p)),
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
      actions: const [BoutonLangue()],
      title: const Text('★ FUN-SPACE', style: TextStyle(color: bleu, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic))),
    body: IndexedStack(index: page, children: [accueil(), const Roue(), const SizedBox(), fil(), Profil()]),
    bottomNavigationBar: barre(page, (i) => i == 2 ? publier() : setState(() => page = i)),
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
    const Text('Roue du hasard 🎯', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
    const SizedBox(height: 16),
    Center(child: SizedBox(width: 310, height: 310, child: Stack(alignment: Alignment.center, children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x668B4DFF), blurRadius: 30, spreadRadius: 4)]),
        child: AnimatedRotation(
          turns: tours,
          duration: const Duration(seconds: 4),
          curve: Curves.easeOutQuart,
          onEnd: () => setState(() {
            tourne = false;
            resultat = options[(((1 - tours % 1) % 1) * options.length).floor()];
          }),
          child: CustomPaint(size: const Size(290, 290), painter: Secteurs(options)),
        ),
      ),
      FloatingActionButton.large(heroTag: null, shape: const CircleBorder(), backgroundColor: bleu,
        onPressed: lancer, child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 50)),
      const Positioned(top: -18, child: Icon(Icons.arrow_drop_down, size: 64, color: Color(0xFF0A1F6B))),
    ]))),
    SizedBox(height: 70, child: Center(child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      transitionBuilder: (w, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: w),
      child: Text(resultat.isEmpty ? (tourne ? 'Ça tourne…' : 'À toi de jouer !') : '🎉 $resultat !',
        key: ValueKey('$resultat$tourne'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: bleu)),
    ))),
    TextField(
      decoration: InputDecoration(hintText: tr('Mes choix, séparés par des virgules'), filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20))),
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
    const couleurs = [Color(0xFFFF3D8B), Color(0xFF8B4DFF), Color(0xFF1677FF), Color(0xFF12B76A), Color(0xFFFF8A1F), Color(0xFFFFC414)];
    final a = 2 * pi / options.length, r = s.width / 2;
    canvas.translate(r, r);
    for (var i = 0; i < options.length; i++) {
      canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), -pi / 2 + i * a, a, true,
        Paint()..color = couleurs[i % couleurs.length]);
      canvas.save();
      canvas.rotate((i + .5) * a);
      final t = TextPainter(textDirection: TextDirection.ltr,
        text: TextSpan(text: tr(options[i]), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)))..layout(maxWidth: 90);
      t.paint(canvas, Offset(-t.width / 2, -r * .75));
      canvas.restore();
    }
  }
  @override
  bool shouldRepaint(Secteurs old) => true;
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
  Widget build(BuildContext context) => fond(widget.titre, Padding(padding: const EdgeInsets.all(24), child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        transitionBuilder: (w, a) => ScaleTransition(scale: a, child: RotationTransition(turns: Tween(begin: .9, end: 1.0).animate(a), child: w)),
        child: Container(
          key: ValueKey(i), height: 300, width: double.infinity, alignment: Alignment.center,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(36)),
          child: Text(widget.textes[i], textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: bleu)),
        ),
      ),
      const SizedBox(height: 28),
      FilledButton.icon(
        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: bleu, minimumSize: const Size.fromHeight(58)),
        onPressed: () => setState(() => i = (i + 1) % widget.textes.length),
        icon: const Icon(Icons.arrow_forward_rounded), label: const Text('Suivant')),
    ],
  )));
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
    final fin = gagne('❌') ? '❌ gagne ! 🎉' : gagne('⭕') ? '⭕ gagne ! 🎉' : !c.contains('') ? 'Égalité' : null;
    return fond('Morpion', Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(fin ?? 'Au tour de $j', style: const TextStyle(fontSize: 30, color: Colors.white, fontWeight: FontWeight.w900)),
      GridView.count(shrinkWrap: true, crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, padding: const EdgeInsets.all(24), children: [
        for (var i = 0; i < 9; i++)
          GestureDetector(
            onTap: () {
              if (fin == null && c[i] == '') setState(() { c[i] = j; j = j == '❌' ? '⭕' : '❌'; });
            },
            child: Container(alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
              child: AnimatedScale(scale: c[i] == '' ? 0 : 1, duration: const Duration(milliseconds: 350), curve: Curves.elasticOut,
                child: Text(c[i], style: const TextStyle(fontSize: 46)))),
          ),
      ]),
      FilledButton(onPressed: () => setState(() => c = List.filled(9, '')), child: const Text('Rejouer')),
    ]));
  }
}

Widget fond(String titre, Widget corps) => Container(
  decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [bleu, violet])),
  child: Scaffold(backgroundColor: Colors.transparent,
    appBar: AppBar(title: Text(titre), backgroundColor: Colors.transparent, foregroundColor: Colors.white),
    body: corps),
);

Widget entree(int i, Widget w) => TweenAnimationBuilder<double>(
  tween: Tween(begin: 0, end: 1),
  duration: Duration(milliseconds: 450 + i * 160),
  curve: Curves.easeOutCubic,
  builder: (_, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 60 * (1 - t)), child: child)),
  child: w,
);

class Flottant extends StatefulWidget {
  final Widget child;
  const Flottant(this.child, {super.key});
  @override
  State<Flottant> createState() => _FlottantState();
}

class _FlottantState extends State<Flottant> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: a, child: widget.child,
    builder: (_, child) => Transform.translate(offset: Offset(0, -10 * Curves.easeInOut.transform(a.value)), child: child));
}

Widget jauge(double v, bool choisi) => TweenAnimationBuilder<double>(
  tween: Tween(begin: 0, end: v),
  duration: const Duration(milliseconds: 700),
  curve: Curves.easeOutCubic,
  builder: (_, t, __) => LinearProgressIndicator(value: t, minHeight: 46, borderRadius: BorderRadius.circular(16),
    color: choisi ? const Color(0xFF8FB4FF) : const Color(0xFFCBDBFF), backgroundColor: const Color(0xFFEEF3FF)),
);

Widget barre(int page, ValueChanged<int> aller) => Container(
  decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    boxShadow: [BoxShadow(color: Color(0x220B4DFF), blurRadius: 20)]),
  child: SafeArea(child: SizedBox(height: 74, child: Row(children: [
    for (final (i, (icone, nom)) in const [
      (Icons.home_rounded, 'Accueil'), (Icons.casino_rounded, 'Roue'), (Icons.add_rounded, 'Publier'),
      (Icons.forum_rounded, 'Communauté'), (Icons.person_rounded, 'Profil'),
    ].indexed)
      Expanded(child: InkResponse(onTap: () => aller(i), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: i == 2 ? 52 : (page == i ? 52 : 36), height: i == 2 ? 44 : 34,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
            color: i == 2 ? bleu : page == i ? const Color(0xFFE3EBFF) : Colors.transparent),
          child: Icon(icone, size: 28, color: i == 2 ? Colors.white : page == i ? bleu : Colors.blueGrey)),
        Text(nom, maxLines: 1, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: page == i ? bleu : Colors.blueGrey)),
      ]))),
  ]))),
);
