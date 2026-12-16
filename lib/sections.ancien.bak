import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import 'langue.dart';
import 'main.dart';

final fils = <String, List<String>>{};
final faits = <String>{};
String pseudo = 'Moi';

Widget boite(Widget w) => Card(color: Colors.white, margin: const EdgeInsets.only(bottom: 12),
  child: Padding(padding: const EdgeInsets.all(8), child: w));

class Questions extends StatefulWidget {
  const Questions({super.key});
  @override
  State<Questions> createState() => _QuestionsState();
}

class _QuestionsState extends State<Questions> {
  @override
  Widget build(BuildContext context) => fond('Questions', ListView(padding: const EdgeInsets.all(16), children: [
    for (final q in ['Ton super-pouvoir préféré ?', 'Ton plat préféré ?', 'Ton plus grand fou rire ?', 'Où partirais-tu demain ?', 'Ta chanson du moment ?'])
      boite(ListTile(
        leading: const Icon(Icons.chat_bubble_rounded, color: bleu),
        title: Text(q, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${fils[q]?.length ?? 0} réponses'),
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => Discussion(q)));
          setState(() {});
        },
      )),
  ]));
}

class Discussion extends StatefulWidget {
  final String sujet;
  const Discussion(this.sujet, {super.key});
  @override
  State<Discussion> createState() => _DiscussionState();
}

class _DiscussionState extends State<Discussion> {
  final champ = TextEditingController();
  void envoyer() {
    if (champ.text.trim().isEmpty) return;
    setState(() => (fils[widget.sujet] ??= []).add(champ.text.trim()));
    champ.clear();
  }

  @override
  Widget build(BuildContext context) {
    final liste = fils[widget.sujet] ?? [];
    return fond('FUN-SPACE', Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      boite(Padding(padding: const EdgeInsets.all(14), child: Text(widget.sujet,
        textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: bleu)))),
      Expanded(child: liste.isEmpty
        ? const Center(child: Text('Sois le premier à répondre !', style: TextStyle(color: Colors.white, fontSize: 18)))
        : ListView(children: [for (final r in liste) boite(ListTile(leading: const CircleAvatar(child: Icon(Icons.person)), title: Text(pseudo), subtitle: Text(r)))])),
      ValueListenableBuilder(valueListenable: anglais, builder: (_, __, ___) => TextField(
        controller: champ,
        onSubmitted: (_) => envoyer(),
        decoration: InputDecoration(hintText: tr('Écris ta réponse'), filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
          suffixIcon: IconButton(icon: const Icon(Icons.send, color: bleu), onPressed: envoyer)),
      )),
    ])));
  }
}

class Defis extends StatelessWidget {
  const Defis({super.key});
  @override
  Widget build(BuildContext context) => fond('Défis', ListView(padding: const EdgeInsets.all(16), children: const [
    Defi('Imite un animal'), Defi('Fais un compliment'), Defi('Chante 10 secondes'), Defi('Fais 10 sauts'),
  ]));
}

class Defi extends StatefulWidget {
  final String nom;
  const Defi(this.nom, {super.key});
  @override
  State<Defi> createState() => _DefiState();
}

class _DefiState extends State<Defi> {
  Timer? chrono;
  int reste = 30;
  @override
  void dispose() {
    chrono?.cancel();
    super.dispose();
  }

  void lancer() => setState(() {
    reste = 30;
    chrono = Timer.periodic(const Duration(seconds: 1), (c) => setState(() {
      if (--reste == 0) {
        c.cancel();
        chrono = null;
      }
    }));
  });

  @override
  Widget build(BuildContext context) {
    final fait = faits.contains(widget.nom), actif = chrono != null;
    return boite(Column(children: [
      ListTile(
        leading: const Icon(Icons.emoji_events, color: Colors.orange, size: 36),
        title: Text(widget.nom, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(actif ? '⏱ $reste s' : '+20 pts'),
        trailing: fait ? const Text('Réussi ✅') : FilledButton(
          onPressed: actif ? () => setState(() {
            chrono!.cancel();
            faits.add(widget.nom);
          }) : lancer,
          child: Text(actif ? 'J’ai réussi !' : 'Relever')),
      ),
      if (actif && !fait) LinearProgressIndicator(value: reste / 30),
    ]));
  }
}

class Profil extends StatefulWidget {
  const Profil({super.key});
  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  @override
  Widget build(BuildContext context) {
    final points = faits.length * 20;
    final miens = posts.where((p) => p.auteur == 'Moi');
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(32), gradient: const LinearGradient(colors: [bleu, violet])),
        child: Column(children: [
          const CircleAvatar(radius: 48, backgroundColor: Colors.white, child: Text('😎', style: TextStyle(fontSize: 50))),
          Text(pseudo, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          Text('Niveau ${1 + points ~/ 40} • $points pts', style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: (points % 40) / 40, color: Colors.amber),
        ])),
      const SizedBox(height: 12),
      ValueListenableBuilder(valueListenable: anglais, builder: (_, en, __) => boite(Column(children: [
        TextField(
          decoration: InputDecoration(labelText: tr('Mon pseudo'), prefixIcon: const Icon(Icons.edit)),
          onSubmitted: (v) => setState(() {
            if (v.trim().isNotEmpty) pseudo = v.trim();
          })),
        SwitchListTile(title: const Text('English'), value: en, onChanged: (v) => anglais.value = v),
        ListTile(leading: const Icon(Icons.article), title: const Text('Mes publications'), trailing: Text('${miens.length}')),
      ]))),
      for (final p in miens) boite(ListTile(title: Text(p.texte), subtitle: Text('❤️ ${p.likes}'))),
    ]);
  }
}
class JeuRoue extends StatefulWidget {
  const JeuRoue({super.key});
  @override
  State<JeuRoue> createState() => _JeuRoueState();
}

class _JeuRoueState extends State<JeuRoue> with SingleTickerProviderStateMixin {
  final _r = math.Random();
  late final AnimationController _ctrl;
  double _debut = 0, _fin = 0;
  int? _sel;
  List<String>? _texte;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 4))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _fini();
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double get _angle =>
      _debut + (_fin - _debut) * Curves.easeOutCubic.transform(_ctrl.value);

  void _lancer() {
    if (_ctrl.isAnimating) return;
    _debut = _fin;
    _fin = _debut +
        (5 + _r.nextInt(3)) * 2 * math.pi +
        _r.nextDouble() * 2 * math.pi;
    setState(() => _texte = null);
    _ctrl.forward(from: 0);
  }

  void _fini() {
    final n = secteursRoue.length;
    final s = 2 * math.pi / n;
    final tour = 2 * math.pi;
    final a = (((-math.pi / 2 - _fin) % tour) + tour) % tour;
    final i = (a / s).floor() % n;
    final m = secteursRoue[i];
    Donnees.parties++;
    Donnees.maj.value++;
    setState(() {
      _sel = i;
      _texte = m.textes[_r.nextInt(m.textes.length)];
    });
  }

  @override
  Widget build(BuildContext context) {
    return EcranJeu(
      titre: t('La roue du destin', 'Wheel of fate'),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: SizedBox(
              width: 300,
              height: 320,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: 20,
                    child: AnimatedBuilder(
                      animation: _ctrl,
                      builder: (c, _) => CustomPaint(
                        size: const Size(300, 300),
                        painter: RouePainter(
                          _angle,
                          secteursRoue.map((m) => m.couleur).toList(),
                          secteursRoue.map((m) => tr(m.nom)).toList(),
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    top: -2,
                    child: Icon(Icons.arrow_drop_down_rounded,
                        size: 60, color: Neon.jaune),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: BoutonNeon(
              label: t('Lance la roue', 'Spin the wheel'),
              icone: Icons.autorenew_rounded,
              onTap: _lancer,
            ),
          ),
          const SizedBox(height: 20),
          if (_texte != null && _sel != null)
            Carte(
              lueur: secteursRoue[_sel!].couleur,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr(secteursRoue[_sel!].nom),
                      style: TextStyle(
                          color: secteursRoue[_sel!].couleur,
                          fontWeight: FontWeight.w900,
                          fontSize: 14)),
                  const SizedBox(height: 8),
                  Text(tr(_texte!),
                      style: const TextStyle(
                          color: Neon.texte,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.3)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class JeuCompat extends StatefulWidget {
  const JeuCompat({super.key});
  @override
  State<JeuCompat> createState() => _JeuCompatState();
}

class _JeuCompatState extends State<JeuCompat> {
  final a = TextEditingController();
  final b = TextEditingController();
  int? pct;

  @override
  void dispose() {
    a.dispose();
    b.dispose();
    super.dispose();
  }

  int _score(String x, String y) {
    final l = [x.trim().toLowerCase(), y.trim().toLowerCase()]..sort();
    var h = 7;
    for (final u in l.join('|').codeUnits) {
      h = (h * 31 + u) % 1000003;
    }
    return 40 + h % 61;
  }

  List<String> _msg(int p) {
    if (p >= 90) return ["Âmes sœurs ! 💞", "Soulmates! 💞"];
    if (p >= 75) return ["Très forte alchimie 🔥", "Great chemistry 🔥"];
    if (p >= 60) return ["Ça peut devenir quelque chose 😉", "Could become something 😉"];
    return ["Amis d'abord, le reste viendra 🌱", "Friends first, the rest will come 🌱"];
  }

  @override
  Widget build(BuildContext context) {
    return EcranJeu(
      titre: t('Compatibilité', 'Compatibility'),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Carte(
            lueur: Neon.rose,
            child: Column(children: [
              TextField(
                controller: a,
                style: const TextStyle(color: Neon.texte),
                decoration: champ(t('Premier prénom', 'First name')),
              ),
              const SizedBox(height: 12),
              const Icon(Icons.favorite_rounded, color: Neon.rose, size: 30),
              const SizedBox(height: 12),
              TextField(
                controller: b,
                style: const TextStyle(color: Neon.texte),
                decoration: champ(t('Deuxième prénom', 'Second name')),
              ),
              const SizedBox(height: 16),
              BoutonNeon(
                label: t('Calculer', 'Calculate'),
                icone: Icons.bolt_rounded,
                couleur: Neon.rose,
                onTap: () {
                  if (a.text.trim().isEmpty || b.text.trim().isEmpty) return;
                  FocusScope.of(context).unfocus();
                  Donnees.parties++;
                  Donnees.maj.value++;
                  setState(() => pct = _score(a.text, b.text));
                },
              ),
            ]),
          ),
          const SizedBox(height: 24),
          if (pct != null)
            Column(children: [
              TweenAnimationBuilder<double>(
                key: ValueKey('$pct-${a.text}-${b.text}'),
                tween: Tween<double>(begin: 0, end: pct! / 100),
                duration: const Duration(milliseconds: 1400),
                curve: Curves.easeOutCubic,
                builder: (ctx, v, _) => Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 150,
                      height: 150,
                      child: CircularProgressIndicator(
                        value: v,
                        strokeWidth: 12,
                        backgroundColor: Neon.carte,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Neon.rose),
                      ),
                    ),
                    Text('${(v * 100).round()}%',
                        style: const TextStyle(
                            color: Neon.texte,
                            fontSize: 38,
                            fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(tr(_msg(pct!)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Neon.texte,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
            ]),
        ],
      ),
    );
  }
}

class JeuCartes extends StatefulWidget {
  final List<String> titre, intro;
  final List<Mode> modes;
  const JeuCartes(
      {super.key,
      required this.titre,
      required this.intro,
      required this.modes});
  @override
  State<JeuCartes> createState() => _JeuCartesState();
}

class _JeuCartesState extends State<JeuCartes> {
  final _r = math.Random();
  Mode? _m;
  List<String>? _txt;
  int _k = 0;

  void _tirer(Mode m) {
    final l = m.textes;
    Donnees.parties++;
    Donnees.maj.value++;
    setState(() {
      _m = m;
      _txt = l[_r.nextInt(l.length)];
      _k++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return EcranJeu(
      titre: tr(widget.titre),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(tr(widget.intro),
              style: const TextStyle(color: Neon.doux, fontSize: 15)),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Carte(
              key: ValueKey(_k),
              lueur: _m?.couleur ?? Neon.violet,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 200),
                child: Center(
                  child: _txt == null
                      ? Text(
                          t('Appuie sur un bouton pour tirer une carte',
                              'Tap a button to draw a card'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Neon.doux, fontSize: 16))
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(tr(_m!.nom),
                                style: TextStyle(
                                    color: _m!.couleur,
                                    fontWeight: FontWeight.w900)),
                            const SizedBox(height: 12),
                            Text(tr(_txt!),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Neon.texte,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    height: 1.3)),
                          ],
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final m in widget.modes)
                BoutonNeon(
                    label: tr(m.nom),
                    couleur: m.couleur,
                    onTap: () => _tirer(m)),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------- Profil ----------

class PageProfil extends StatefulWidget {
  const PageProfil({super.key});
  @override
  State<PageProfil> createState() => _PageProfilState();
}

class _PageProfilState extends State<PageProfil> {
  late final TextEditingController _n =
      TextEditingController(text: Donnees.pseudo.value);

  @override
  void dispose() {
    _n.dispose();
    super.dispose();
  }

  Widget _stat(IconData ic, String label, int n, Color c) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Carte(
          lueur: c,
          pad: const EdgeInsets.symmetric(vertical: 16),
          child: Column(children: [
            Icon(ic, color: c, size: 24),
            const SizedBox(height: 6),
            Text('$n',
                style: const TextStyle(
                    color: Neon.texte,
                    fontSize: 22,
                    fontWeight: FontWeight.w900)),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Neon.doux, fontSize: 11)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Ecoute((c) {
      return SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Entete(t('Profil', 'Profile'),
                t('Ton espace à toi.', 'Your own space.')),
            Center(
              child: ValueListenableBuilder<String>(
                valueListenable: Donnees.pseudo,
                builder: (c2, p, _) => Container(
                  width: 100,
                  height: 100,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: Neon.degrade,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Neon.rose.withOpacity(0.5), blurRadius: 24),
                    ],
                  ),
                  child: Text(p.isEmpty ? '?' : p[0].toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.w900)),
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _n,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Neon.texte, fontSize: 18, fontWeight: FontWeight.w800),
              decoration: champ(t('Ton pseudo', 'Your nickname')),
              onChanged: (v) =>
                  Donnees.pseudo.value = v.trim().isEmpty ? 'Toi' : v.trim(),
            ),
            const SizedBox(height: 18),
            ValueListenableBuilder<int>(
              valueListenable: Donnees.maj,
              builder: (c2, _, __) => Row(children: [
                _stat(Icons.north_east_rounded, t('Questions\nenvoyées', 'Questions\nsent'),
                    Donnees.envoyees.length, Neon.rose),
                _stat(
                    Icons.reply_rounded,
                    t('Réponses', 'Answers'),
                    Donnees.recues.where((q) => q.r.isNotEmpty).length,
                    Neon.cyan),
                _stat(Icons.sports_esports_rounded, t('Parties', 'Games'),
                    Donnees.parties, Neon.jaune),
              ]),
            ),
            const SizedBox(height: 8),
            Carte(
              lueur: Neon.violet,
              child: Row(children: [
                const Icon(Icons.translate_rounded, color: Neon.violet),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(t('Langue', 'Language'),
                      style: const TextStyle(
                          color: Neon.texte,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                ),
                const BoutonLangue(),
              ]),
            ),
          ],
        ),
      );
    });
  }
}
