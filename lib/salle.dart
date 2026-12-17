import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'contenu.dart';
import 'gages.dart';
import 'roue.dart';

// Roues de décision : leur résultat ne devient jamais une dette.
const _sansDette = ['Vérité', 'Oui ou Non', 'Repas', 'Sortie', 'Nombre', 'Qui commence'];

List<Map<String, dynamic>> _dettes() =>
    [for (final s in memoire.getStringList('dettes') ?? <String>[]) jsonDecode(s) as Map<String, dynamic>];

void _ajouterDette(Map<String, dynamic> d) {
  final l = _dettes();
  if (l.any((x) => x['id'] == d['id'])) return;
  memoire.setStringList('dettes', [jsonEncode(d), for (final x in l) jsonEncode(x)]);
}

class PageSalle extends StatefulWidget {
  const PageSalle({super.key});
  @override
  State<PageSalle> createState() => _E();
}

class _E extends State<PageSalle> {
  late final noms = memoire.getStringList('joueurs') ?? [pseudo.value];

  void garder() => memoire.setStringList('joueurs', noms);

  String nouveauCode() {
    const lettres = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return List.generate(5, (_) => lettres[r.nextInt(lettres.length)]).join();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(t('Jouer à plusieurs', 'Play together'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
            padding: const EdgeInsets.all(18),
            decoration: neon(bleu),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(t('EN LIGNE', 'ONLINE'), style: st(12, cyan).copyWith(letterSpacing: 3)),
              Text(t('Chacun sur son téléphone', 'Everyone on their own phone'), style: st(19)),
              const SizedBox(height: 14),
              FilledButton.icon(
                  onPressed: () => aller(context, PagePartie(code: nouveauCode())),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(t('Créer une salle', 'Create a room'))),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                  onPressed: () => saisir(context, t('Code de la salle', 'Room code'), (s) {
                        final c = s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
                        if (c.length == 5) {
                          aller(context, PagePartie(code: c));
                        } else {
                          message(t('Le code fait 5 caractères', 'The code has 5 characters'));
                        }
                      }),
                  icon: const Icon(Icons.login_rounded, color: Colors.white),
                  label: Text(t('Rejoindre avec un code', 'Join with a code'), style: st(14))),
            ])),
        const SizedBox(height: 14),
        Container(
            padding: const EdgeInsets.all(18),
            decoration: verre(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(t('EN LOCAL', 'LOCAL'), style: st(12, accent).copyWith(letterSpacing: 3)),
              Text(t('Un seul téléphone qu’on se passe', 'One phone passed around'), style: st(19, clair)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, children: [
                for (final n in noms)
                  InputChip(
                      label: Text(n),
                      onDeleted: () => setState(() {
                            noms.remove(n);
                            garder();
                          })),
                ActionChip(
                    avatar: const Icon(Icons.person_add_rounded, size: 18),
                    label: Text(t('Ajouter', 'Add')),
                    onPressed: () => saisir(context, t('Prénom du joueur', 'Player name'), (s) {
                          final x = couper(s, 20);
                          if (!noms.contains(x)) {
                            setState(() => noms.add(x));
                            garder();
                          }
                        })),
              ]),
              const SizedBox(height: 10),
              FilledButton(
                  onPressed: noms.length < 2 ? null : () => aller(context, PagePartie(locaux: [...noms])),
                  child: Text(noms.length < 2 ? t('Ajoute au moins 2 joueurs', 'Add at least 2 players') : t('Commencer', 'Start'))),
            ])),
        const SizedBox(height: 14),
        OutlinedButton.icon(
            onPressed: () => aller(context, const PageDettes()),
            icon: const Icon(Icons.receipt_long_rounded),
            label: Text(t('Qui doit quoi', 'Who owes what'))),
      ]));
}

class PageDettes extends StatefulWidget {
  const PageDettes({super.key});
  @override
  State<PageDettes> createState() => _T();
}

class _T extends State<PageDettes> {
  @override
  Widget build(BuildContext context) {
    final l = _dettes();
    return Scaffold(
        appBar: AppBar(title: Text(t('Qui doit quoi', 'Who owes what'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          if (l.isEmpty) Center(child: Text(t('Aucune dette pour le moment', 'No debt yet'), style: TextStyle(color: doux))),
          for (final d in l)
            boite(ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                    d['de'] == pseudo.value
                        ? '${t('Tu dois à', 'You owe')} ${d['a']}'
                        : '${d['de']} ${t('te doit', 'owes you')}',
                    style: st(13, d['de'] == pseudo.value ? rose : vert)),
                subtitle: Text('${d[langue.value]}', style: st(16, clair)),
                trailing: IconButton(
                    tooltip: t('Réglé', 'Settled'),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    onPressed: () => setState(() {
                          memoire.setStringList('dettes', [for (final x in l) if (x['id'] != d['id']) jsonEncode(x)]);
                        })))),
        ]));
  }
}

class PagePartie extends StatefulWidget {
  final String? code; // en ligne
  final List<String>? locaux; // sur un seul téléphone
  const PagePartie({super.key, this.code, this.locaux});
  @override
  State<PagePartie> createState() => _J();
}

class _J extends State<PagePartie> {
  final _r = Random();
  RealtimeChannel? canal;
  bool connecte = false;
  List<String> presents = [];
  Map<String, dynamic> etat = {'v': 0, 'n': 0, 'distance': true, 'scores': <String, dynamic>{}, 'tour': null};

  bool get enLigne => widget.code != null;
  List<String> get joueurs => enLigne ? presents : widget.locaux!;
  int get n => (etat['n'] as num).toInt();
  String get actif => joueurs.isEmpty ? '' : joueurs[n % joueurs.length];
  String get creancier => joueurs.length < 2 ? '' : joueurs[(n + 1) % joueurs.length];
  bool get monTour => !enLigne || actif == pseudo.value;
  bool get chef => !enLigne || (joueurs.isNotEmpty && joueurs.first == pseudo.value);
  bool get distance => enLigne && etat['distance'] == true;
  Map<String, dynamic>? get tour => etat['tour'] == null ? null : Map<String, dynamic>.from(etat['tour'] as Map);

  @override
  void initState() {
    super.initState();
    if (enLigne) connecter();
  }

  void connecter() {
    final c = base.channel('salle-${widget.code}');
    canal = c;
    final arrivee = DateTime.now().millisecondsSinceEpoch;
    c.onBroadcast(
        event: 'etat',
        callback: (p) {
          final brut = p['payload'] is Map ? p['payload'] as Map : p;
          final e = Map<String, dynamic>.from(brut);
          if (mounted && e['v'] is num && (e['v'] as num) > (etat['v'] as num)) setState(() => etat = e);
        }).onPresenceSync((_) {
      final l = <Map<String, dynamic>>[
        for (final s in c.presenceState())
          for (final p in s.presences) p.payload
      ]..sort((a, b) => (a['t'] as num).compareTo(b['t'] as num));
      final noms = {for (final p in l) p['nom'] as String}.toList();
      final nouveau = noms.any((x) => !presents.contains(x));
      if (!mounted) return;
      setState(() => presents = noms);
      // le premier arrivé renvoie la partie en cours aux nouveaux
      if (nouveau && chef && (etat['v'] as num) > 0) envoyer();
    }).subscribe((status, [erreur]) async {
      if (!mounted) return;
      final ok = status == RealtimeSubscribeStatus.subscribed;
      setState(() => connecte = ok);
      if (ok) await c.track({'nom': pseudo.value, 't': arrivee});
    });
  }

  @override
  void dispose() {
    if (canal != null) base.removeChannel(canal!);
    super.dispose();
  }

  void envoyer() => canal?.sendBroadcastMessage(event: 'etat', payload: etat);

  void maj(Map<String, dynamic> changement) {
    setState(() => etat = {...etat, ...changement, 'v': (etat['v'] as num).toInt() + 1});
    envoyer();
  }

  void tirer(Map<String, dynamic> d) => maj({
        'tour': {...d, 'id': '${DateTime.now().microsecondsSinceEpoch}', 'de': actif, 'a': creancier}
      });

  void suivant() => maj({'n': n + 1, 'tour': null});

  void point() {
    final s = Map<String, dynamic>.from(etat['scores'] as Map);
    s[actif] = ((s[actif] ?? 0) as num).toInt() + 1;
    etat = {...etat, 'scores': s};
  }

  void repondre(int rep, {bool gagne = false}) {
    final x = tour!;
    if (x['rep'] != null) return;
    if (gagne) point();
    maj({'tour': {...x, 'rep': rep}});
  }

  void noterDette(Map<String, dynamic> x, String fr, String en) {
    if (x['de'] == pseudo.value || x['a'] == pseudo.value) {
      _ajouterDette({'id': x['id'], 'de': x['de'], 'a': x['a'], 'fr': fr, 'en': en});
    }
  }

  void choisirRoue() => showModalBottomSheet(
      context: context,
      builder: (d) => ListView(padding: const EdgeInsets.all(12), children: [
            for (final c in gages.keys)
              ListTile(
                  leading: Icon(iconeDe(c), color: accent),
                  title: Text(l(c)),
                  onTap: () {
                    Navigator.pop(d);
                    final lot = ([...gages[c]!]..shuffle()).take(10).toList();
                    tirer({
                      'jeu': 'roue',
                      'cat': c,
                      'lot': [for (final v in lot) v.split('|').sublist(1, 3)],
                      'cible': _r.nextInt(lot.length),
                    });
                  }),
          ]));

  Widget jeu(IconData ic, String nom, Color c, VoidCallback f) => Presse(
      onTap: f,
      child: Container(
          padding: const EdgeInsets.all(14),
          decoration: neon(c),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(ic, color: Colors.white, size: 34),
            const SizedBox(height: 6),
            Text(nom, textAlign: TextAlign.center, style: st(14)),
          ])));

  List<Widget> menu() => [
        if (!monTour)
          Center(child: Padding(padding: const EdgeInsets.all(30), child: Text(t('$actif choisit un jeu…', '$actif is choosing…'), style: st(16, doux))))
        else
          GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                jeu(Icons.casino_rounded, t('Roue', 'Wheel'), vert, choisirRoue),
                jeu(Icons.bolt_rounded, t('Défi', 'Dare'), rose, () => tirer({'jeu': 'defi', 'i': _r.nextInt(defis.length)})),
                jeu(Icons.emoji_events_rounded, 'Quiz', violet, () => tirer({'jeu': 'quiz', 'i': _r.nextInt(quiz.length), 'ordre': ([0, 1, 2]..shuffle())})),
                jeu(Icons.compare_arrows_rounded, t('Tu préfères ?', 'Would you rather?'), const Color(0xFFD9690F), () => tirer({'jeu': 'choix', 'i': _r.nextInt(preferences.length)})),
                jeu(Icons.forum_rounded, t('Question', 'Question'), bleu, () {
                  final theme = questions.keys.elementAt(_r.nextInt(questions.length));
                  tirer({'jeu': 'question', 'theme': theme, 'i': _r.nextInt(questions[theme]!.length)});
                }),
              ]),
      ];

  Widget carte(String s, Color c) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(22),
      decoration: neon(c),
      child: Text(s, textAlign: TextAlign.center, style: st(21)));

  Widget bouton(String s, VoidCallback? f, [Color? c]) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
          width: double.infinity,
          child: FilledButton(
              style: c == null ? null : FilledButton.styleFrom(backgroundColor: c, foregroundColor: Colors.white, disabledBackgroundColor: c, disabledForegroundColor: Colors.white),
              onPressed: f,
              child: Text(s, textAlign: TextAlign.center))));

  List<Widget> vueTour(Map<String, dynamic> x) {
    final i = ((x['i'] ?? 0) as num).toInt();
    final rep = x['rep'] == null ? null : (x['rep'] as num).toInt();
    switch (x['jeu']) {
      case 'roue':
        final lot = [for (final v in x['lot'] as List) List<String>.from(v as List)];
        final cible = (x['cible'] as num).toInt();
        final k = langue.value == 'fr' ? 0 : 1;
        final cat = x['cat'] as String;
        final dette = distance && !_sansDette.any(cat.contains);
        return [
          RoueSync(
              key: ValueKey(x['id']),
              noms: [for (final v in lot) v[k]],
              cible: cible,
              tons: palettes[(memoire.getInt('palette') ?? 0) % palettes.length],
              fin: () {
                if (dette) noterDette(x, lot[cible][0], lot[cible][1]);
              },
              resultat: dette
                  ? '${x['de']}, ${t('tu dois à', 'you owe')} ${x['a']} :\n${lot[cible][k]}'
                  : '${x['de']} :\n${lot[cible][k]}'),
        ];
      case 'defi':
        final d = defis[i];
        return [
          carte(l(d.texte), rose),
          if (rep == null && monTour) ...[
            bouton(t('Réussi', 'Done'), () => repondre(1, gagne: true), vert),
            bouton(distance ? t('Pas fait : je te le dois', 'Not done: I owe you') : t('Pas fait', 'Not done'), () {
              if (distance) noterDette(x, d.texte.split('|').first, d.texte.split('|').last);
              repondre(0);
            }, Colors.red.shade700),
          ],
          if (rep == 1) carte(t('${x['de']} a réussi · +1', '${x['de']} did it · +1'), vert),
          if (rep == 0)
            carte(distance ? '${x['de']}, ${t('tu dois à', 'you owe')} ${x['a']} :\n${l(d.texte)}' : t('${x['de']} n’a pas réussi', '${x['de']} failed'), violet),
        ];
      case 'quiz':
        final q = quiz[i];
        return [
          carte(l(q.q), bleu),
          for (final o in List<int>.from(x['ordre'] as List))
            bouton(l(q.choix[o]), rep == null && monTour ? () => repondre(o, gagne: o == 0) : null,
                rep == null ? null : o == 0 ? vert : o == rep ? Colors.red.shade700 : doux),
        ];
      case 'choix':
        final duo = preferences[i].split('~');
        return [
          carte(t('${x['de']}, tu préfères ?', '${x['de']}, would you rather?'), violet),
          for (var o = 0; o < 2; o++)
            bouton(l(duo[o]), rep == null && monTour ? () => repondre(o) : null, rep == null ? bleu : o == rep ? vert : doux),
        ];
      default:
        final liste = questions[x['theme']]!;
        return [
          carte('${x['de']} :\n${l(liste[i % liste.length])}', bleu),
          Text(t('Réponds à voix haute ou par message.', 'Answer out loud or by message.'), textAlign: TextAlign.center, style: TextStyle(color: doux)),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    // Recevoir une dette quand on n'est pas celui qui a cliqué
    final x = tour;
    if (x != null && x['jeu'] == 'defi' && x['rep'] == 0 && distance) {
      final d = defis[(x['i'] as num).toInt()].texte.split('|');
      noterDette(x, d.first, d.last);
    }
    final scores = Map<String, dynamic>.from(etat['scores'] as Map);
    return Scaffold(
        appBar: AppBar(title: Text(enLigne ? '${t('Salle', 'Room')} ${widget.code}' : t('Partie locale', 'Local game')), actions: [
          IconButton(icon: const Icon(Icons.receipt_long_rounded), onPressed: () => aller(context, const PageDettes())),
        ]),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          if (enLigne && !connecte)
            boite(Text(t('Connexion à la salle…', 'Joining the room…'), style: TextStyle(color: clair))),
          if (enLigne)
            boite(Row(children: [
              Expanded(child: Text('${t('Code à partager', 'Code to share')} : ${widget.code}', style: st(16, clair))),
              IconButton(
                  icon: Icon(Icons.copy_rounded, color: accent),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: widget.code!));
                    message(t('Code copié', 'Code copied'));
                  }),
            ])),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final j in joueurs)
              Chip(
                  backgroundColor: j == actif ? bleu : surface,
                  side: BorderSide(color: j == actif ? cyan : doux),
                  label: Text('$j  ·  ${scores[j] ?? 0}', style: st(13, j == actif ? Colors.white : clair))),
          ]),
          if (enLigne)
            SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t('À distance (les gages deviennent des dettes)', 'Remote (dares become debts)'), style: TextStyle(color: clair, fontSize: 14)),
                value: etat['distance'] == true,
                onChanged: chef && connecte ? (v) => maj({'distance': v}) : null),
          const SizedBox(height: 10),
          if (joueurs.length < 2)
            boite(Text(t('En attente d’au moins un autre joueur…', 'Waiting for another player…'), textAlign: TextAlign.center, style: TextStyle(color: clair)))
          else ...[
            Center(child: Text(monTour && enLigne ? t('À TOI DE JOUER', 'YOUR TURN') : '${t('Au tour de', 'Turn of')} $actif', style: st(18, accent))),
            const SizedBox(height: 14),
            if (x == null) ...menu() else ...vueTour(x),
            if (x != null && (monTour || chef)) ...[
              const SizedBox(height: 8),
              bouton(t('Tour suivant', 'Next turn'), suivant),
            ],
          ],
        ]));
  }
}

/// Roue identique sur tous les téléphones : la case d'arrivée est déjà choisie.
class RoueSync extends StatefulWidget {
  final List<String> noms;
  final int cible;
  final List<Color> tons;
  final VoidCallback fin;
  final String resultat;
  const RoueSync({super.key, required this.noms, required this.cible, required this.tons, required this.fin, required this.resultat});
  @override
  State<RoueSync> createState() => _Y();
}

class _Y extends State<RoueSync> with SingleTickerProviderStateMixin {
  late final a = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  bool fini = false;

  @override
  void initState() {
    super.initState();
    a.forward().then((_) {
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      widget.fin();
      setState(() => fini = true);
    });
  }

  @override
  void dispose() {
    a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arrivee = 10 * pi + 2 * pi - (widget.cible + 0.5) * 2 * pi / widget.noms.length;
    return Column(children: [
      Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFF060A1C), borderRadius: BorderRadius.circular(30), border: Border.all(color: cyan)),
          child: Column(children: [
            const Icon(Icons.keyboard_double_arrow_down_rounded, color: rose, size: 30),
            AnimatedBuilder(
                animation: a,
                builder: (_, __) => FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                        width: 340,
                        height: 340,
                        child: Stack(alignment: Alignment.center, children: [
                          Transform.rotate(
                              angle: arrivee * Curves.easeOutQuart.transform(a.value),
                              child: CustomPaint(size: const Size(304, 304), painter: Disque(widget.noms, widget.tons))),
                          CustomPaint(size: const Size(340, 340), painter: Cadran(a.value)),
                        ])))),
          ])),
      const SizedBox(height: 12),
      if (fini)
        Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(20),
            decoration: neon(violet),
            child: Text(widget.resultat, textAlign: TextAlign.center, style: st(20))),
    ]);
  }
}
