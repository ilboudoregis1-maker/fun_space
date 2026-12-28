import 'dart:async';
import 'plateau.dart';
import 'entree_plateau.dart';
import 'icones.dart';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'contenu.dart';
import 'gages.dart';
import 'roue.dart';
import 'compte.dart';
import 'prefere.dart';
import 'mes_contacts.dart';

const maxJoueurs = 10;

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

  void rejoindre() => saisir(context, t('Code de la salle', 'Room code'), (s) {
        final c = s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
        if (c.length == 5) {
          ouvrirSalle(c);
        } else {
          message(t('Le code fait 5 caractères', 'The code has 5 characters'));
        }
      });

  void ajouter() => saisir(context, t('Prénom du joueur', 'Player name'), (s) {
        final x = couper(s, 20);
        if (!noms.contains(x) && noms.length < maxJoueurs) {
          setState(() => noms.add(x));
          garder();
        }
      });

  String? get salleActive => memoire.getString('salle_active');

  void ouvrirSalle(String c) {
    memoire.setString('salle_active', c);
    aller(context, PagePartie(code: c));
  }

  Future<void> partager(String c) async {
    await Clipboard.setData(ClipboardData(text: t('Rejoins ma salle sur Fun Space ! Code : $c', 'Join my Fun Space room! Code: $c')));
    message(t('Message copié, colle-le dans ta conversation', 'Message copied, paste it in your chat'));
  }

  Widget carteSalle(String c) => Container(
      padding: const EdgeInsets.all(20),
      decoration: neon(const Color(0xFF14B86A)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t('TA SALLE', 'YOUR ROOM'), style: st(12, vert).copyWith(letterSpacing: 3)),
        const SizedBox(height: 8),
        Center(child: SelectableText(c, style: st(34, clair).copyWith(letterSpacing: 8))),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () => partager(c), icon: const Icon(Icons.send_rounded), label: Text(t('Envoyer le code', 'Send the code'))),
        const SizedBox(height: 8),
        OutlinedButton.icon(
            onPressed: () => aller(context, PageContacts(code: c)),
            icon: const Icon(Icons.group_add_rounded),
            label: Text(t('Inviter mes contacts', 'Invite my contacts'))),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: () => ouvrirSalle(c),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(t('Reprendre', 'Resume')))),
          IconButton(
              tooltip: t('Oublier cette salle', 'Forget this room'),
              onPressed: () => setState(() => memoire.remove('salle_active')),
              icon: const Icon(Icons.close_rounded)),
        ]),
      ]));

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(t('Jouer à plusieurs', 'Play together'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (salleActive != null) ...[carteSalle(salleActive!), const SizedBox(height: 12)],
        Container(
            padding: const EdgeInsets.all(22),
            decoration: neon(const Color(0xFF7B2FFF)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('EN LIGNE', 'ONLINE'), style: st(12, cyan).copyWith(letterSpacing: 3)),
                  Text(t('Chacun sur son téléphone', 'Everyone on their own phone'), style: st(21)),
                ])),
                const Flotte(Icon(Icons.public_rounded, color: Colors.white, size: 62)),
              ]),
              const SizedBox(height: 18),
              FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF3A0B78)),
                  onPressed: () => ouvrirSalle(nouveauCode()),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(t('Créer une salle', 'Create a room'))),
            ])),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(22), decoration: neon(const Color(0xFF7B2FFF)), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70)),
                  onPressed: rejoindre,
                  icon: const Icon(Icons.login_rounded),
                  label: Text(t('Rejoindre avec un code', 'Join with a code'))),
            ])),
        const SizedBox(height: 16),
        Container(
            padding: const EdgeInsets.all(20),
            decoration: verre(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(t('EN LOCAL', 'LOCAL'), style: st(12, accent).copyWith(letterSpacing: 3)),
              Text(t('Un téléphone qu’on se passe', 'One phone passed around'), style: st(19, clair)),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 4, children: [
                for (final n in noms)
                  InputChip(
                      avatar: CircleAvatar(backgroundColor: const Color(0xFF7B2FFF), child: Text(n.isEmpty ? '?' : n[0].toUpperCase(), style: st(12))),
                      label: Text(n),
                      onDeleted: () => setState(() {
                            noms.remove(n);
                            garder();
                          })),
                if (noms.length < maxJoueurs) ActionChip(avatar: const Icon(Icons.person_add_rounded, size: 18), label: Text(t('Ajouter', 'Add')), onPressed: ajouter),
              ]),
              const SizedBox(height: 8),
              Text('${noms.length} / $maxJoueurs ${t('joueurs', 'players')}', style: TextStyle(color: doux)),
              const SizedBox(height: 12),
              FilledButton(
                  onPressed: noms.isEmpty ? null : () => aller(context, PagePartie(locaux: [...noms])),
                  child: Text(noms.length == 1 ? t('Jouer en solo', 'Play solo') : t('Commencer', 'Start'))),
            ])),
        const SizedBox(height: 16),
        OutlinedButton.icon(
            onPressed: () => aller(context, const PageDettes()),
            icon: const Icon(Icons.receipt_long_rounded),
            label: Text(t('Qui doit quoi', 'Who owes what'))),
        const SizedBox(height: 12),
        OutlinedButton.icon(
            onPressed: () => aller(context, const PageContacts()),
            icon: const Icon(Icons.people_alt_rounded),
            label: Text(t('Mes contacts', 'My contacts'))),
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

class _J extends State<PagePartie> with SingleTickerProviderStateMixin {
  late final onglets = TabController(length: 2, vsync: this);
  final saisie = TextEditingController();
  List<Map<String, dynamic>> discussion = [];
  int nonLus = 0;
  bool chatOuvert = true;
  final effaces = <String>{};
  final _r = Random();
  RealtimeChannel? canal;
  bool connecte = false;
  List<String> presents = [];
  final votes = <String, Map<String, int>>{};
  Map<String, dynamic> etat = {'v': 0, 'n': 0, 'distance': true, 'scores': <String, dynamic>{}, 'tour': null};

  bool get enLigne => widget.code != null;
  List<String> get joueurs => enLigne ? presents.take(maxJoueurs).toList() : widget.locaux!;
  bool get complet => enLigne && presents.indexOf(pseudo.value) >= maxJoueurs;
  int get n => (etat['n'] as num).toInt();
  String get actif => joueurs.isEmpty ? '' : joueurs[n % joueurs.length];
  String get creancier => joueurs.length < 2 ? '' : joueurs[(n + 1) % joueurs.length];
  bool get monTour => !enLigne || actif == pseudo.value;
  bool get chef => !enLigne || (joueurs.isNotEmpty && joueurs.first == pseudo.value);
  bool get distance => enLigne && joueurs.length > 1 && etat['distance'] == true;
  Map<String, dynamic>? get tour => etat['tour'] == null ? null : Map<String, dynamic>.from(etat['tour'] as Map);

  @override
  void initState() {
    super.initState();
    onglets.addListener(() => setState(() {
          if (onglets.index == 0 && chatOuvert) nonLus = 0;
        }));
    if (enLigne) connecter();
    if (enLigne) chargerSalle();
    if (enLigne) memoire.setString('salle_active', widget.code!);
  }

  void connecter() {
    final c = base.channel('salle-${widget.code}');
    canal = c;
    Timer.periodic(const Duration(seconds: 4), (tm) {
      if (!mounted || canal != c) {
        tm.cancel();
      } else if (connecte && (etat['v'] as num) > 0) {
        envoyer();
      }
    });
    final arrivee = DateTime.now().millisecondsSinceEpoch;
    c.onBroadcast(
        event: 'etat',
        callback: (p) {
          final brut = p['payload'] is Map ? p['payload'] as Map : p;
          final e = Map<String, dynamic>.from(brut);
          if (mounted && e['v'] is num && (e['v'] as num) > (etat['v'] as num)) setState(() => etat = e);
        }).onBroadcast(
        event: 'vote',
        callback: (p) {
          final m = p['payload'] is Map ? p['payload'] as Map : p;
          if (mounted) setState(() => votes.putIfAbsent('${m['id']}', () => {})['${m['nom']}'] = (m['o'] as num).toInt());
        }).onBroadcast(
        event: 'chat',
        callback: (p) => recevoir([p['payload'] is Map ? p['payload'] as Map : p])).onBroadcast(
        event: 'historique',
        callback: (p) {
          final brut = p['payload'] is Map ? p['payload'] as Map : p;
          recevoir(brut['messages'] as List);
        }).onPresenceSync((_) {
      final l = <Map<String, dynamic>>[
        for (final s in c.presenceState())
          for (final p in s.presences) p.payload
      ]..sort((a, b) => (a['t'] as num).compareTo(b['t'] as num));
      final noms = {for (final p in l) p['nom'] as String}.toList();
      final nouveau = noms.any((x) => !presents.contains(x));
      if (!mounted) return;
      setState(() => presents = noms);
      // chacun renvoie son vote aux nouveaux
      final enCours = tour == null ? null : votes['${tour!['id']}']?[pseudo.value];
      if (nouveau && enCours != null) c.sendBroadcastMessage(event: 'vote', payload: {'id': '${tour!['id']}', 'nom': pseudo.value, 'o': enCours});
      // le premier arrivé renvoie la partie en cours aux nouveaux
      if (nouveau && chef) {
        if ((etat['v'] as num) > 0) envoyer();
        if (discussion.isNotEmpty) c.sendBroadcastMessage(event: 'historique', payload: {'messages': discussion});
      }
    }).subscribe((status, [erreur]) async {
      if (!mounted) return;
      final ok = status == RealtimeSubscribeStatus.subscribed;
      setState(() => connecte = ok);
      if (ok) await c.track({'nom': pseudo.value, 't': arrivee});
    });
  }

  /// Ajoute les messages reçus, sans doublon, du plus ancien au plus récent.
  void recevoir(List recus) {
    if (!mounted) return;
    setState(() {
      for (final r in recus) {
        final m = Map<String, dynamic>.from(r as Map);
        if (m['id'] == null || effaces.contains(m['id']) || discussion.any((x) => x['id'] == m['id'])) continue;
        discussion.add(m);
        if ((onglets.index != 0 || !chatOuvert) && m['nom'] != pseudo.value) nonLus++;
      }
      discussion.sort((a, b) => (a['h'] as num).compareTo(b['h'] as num));
      if (discussion.length > 100) discussion.removeRange(0, discussion.length - 100);
    });
  }

  void ecrire() {
    final texte = saisie.text.trim();
    if (texte.isEmpty || !connecte || complet) return;
    final h = DateTime.now().millisecondsSinceEpoch;
    final m = {'id': '${pseudo.value}-$h', 'nom': pseudo.value, 'msg': couper(texte, 300), 'h': h};
    canal?.sendBroadcastMessage(event: 'chat', payload: m);
    saisie.clear();
    recevoir([m]);
    sauverChat();
  }

  Future<void> finirJeu() async {
    await sauverEtat();
    await sauverChat();
    memoire.remove('salle_active');
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    onglets.dispose();
    saisie.dispose();
    if (canal != null) base.removeChannel(canal!);
    super.dispose();
  }

  void voter(String id, int o) {
    if (!connecte || complet) return;
    setState(() => votes.putIfAbsent(id, () => {})[pseudo.value] = o);
    canal?.sendBroadcastMessage(event: 'vote', payload: {'id': id, 'nom': pseudo.value, 'o': o});
  }

  void envoyer() => canal?.sendBroadcastMessage(event: 'etat', payload: etat);

  Future<void> chargerSalle() async {
    try {
      final r = await base.from('fs_salles').select('etat,chat').eq('code', widget.code!).maybeSingle();
      if (r == null || !mounted) return;
      final e = r['etat'];
      if (e is Map && (e['v'] as num? ?? 0) > (etat['v'] as num)) setState(() => etat = Map<String, dynamic>.from(e));
      final ch = r['chat'];
      if (ch is List) recevoir(ch);
    } catch (_) {}
  }

  Future<void> sauverEtat() async {
    if (!enLigne || !chef) return;
    try {
      await base.from('fs_salles').upsert({'code': widget.code, 'chef': base.auth.currentUser?.id, 'etat': etat});
    } catch (_) {}
  }

  Future<void> sauverChat() async {
    if (!enLigne) return;
    try {
      await base.from('fs_salles').upsert({'code': widget.code, 'chat': discussion});
    } catch (_) {}
  }

  void maj(Map<String, dynamic> changement) {
    setState(() => etat = {...etat, ...changement, 'v': (etat['v'] as num).toInt() + 1});
    envoyer();
    sauverEtat();
  }

  void tirer(Map<String, dynamic> d) => maj({
        'tour': {...d, 'id': '${DateTime.now().microsecondsSinceEpoch}', 'de': actif, 'a': creancier}
      });

  void suivant() {
    final x = tour;
    final journal = List.from(etat['journal'] as List? ?? []);
    if (x != null) journal.insert(0, {'n': n + 1, 'nom': x['de'], 'jeu': x['jeu']});
    maj({'n': n + 1, 'tour': null, 'journal': journal.take(20).toList()});
  }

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
                    final lot = casesDe(c, 50, melange: true);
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

  Widget carteJeu(IconData ic, String nom, String sous, Color c, VoidCallback f) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Presse(
          onTap: f,
          child: Container(
              padding: const EdgeInsets.all(14),
              decoration: verre(c),
              child: Row(children: [
                Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
                    child: Icon(ic, color: c, size: 26)),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nom, style: st(16, clair)),
                  Text(sous, style: TextStyle(color: doux, fontSize: 12)),
                ])),
                Icon(Icons.chevron_right_rounded, color: doux),
              ]))));

  List<Widget> menu() => [
        if (!monTour)
          Center(child: Padding(padding: const EdgeInsets.all(30), child: Text(t('$actif choisit un jeu…', '$actif is choosing…'), style: st(16, doux))))
        else ...[
          Padding(padding: const EdgeInsets.fromLTRB(2, 4, 2, 12), child: Text(t('Choisis un jeu', 'Pick a game'), style: st(18, clair))),
          carteJeu(Icons.casino_rounded, t('Roue', 'Wheel'), t('Tire une case au hasard', 'Spin for a random slice'), vert, choisirRoue),
          carteJeu(Icons.bolt_rounded, t('Défi', 'Dare'), t('Un gage à relever', 'A dare to take on'), rose, () => tirer({'jeu': 'defi', 'i': _r.nextInt(defis.length)})),
          carteJeu(Icons.compare_arrows_rounded, t('Tu préfères ?', 'Would you rather?'), t('Choisis ton camp', 'Pick a side'), const Color(0xFFD9690F), () => tirer({'jeu': 'choix', 'i': _r.nextInt(preferences.length)})),
          carteJeu(Icons.forum_rounded, t('Question', 'Question'), t('Une question à partager', 'A question to share'), bleu, () {
            final theme = questions.keys.elementAt(_r.nextInt(questions.length));
            tirer({'jeu': 'question', 'theme': theme, 'i': _r.nextInt(questions[theme]!.length)});
          }),
        ],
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
        final dette = distance && x['a'] != '' && !_sansDette.any(cat.contains);
        return [
          RoueSync(
              key: ValueKey(x['id']),
              noms: [for (final v in lot) v[k]],
              cible: cible,
              tons: tonsDe(cat, memoire.getInt('palette') ?? -1),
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
      case 'choix':
        final pfs = preferences;
        final duo = (pfs.isEmpty ? 'Choix A|Choice A~Choix B|Choice B~' : pfs[i % pfs.length]).split('~');
        final id = '${x['id']}';
        final v = votes[id] ?? <String, int>{};
        final mien = enLigne ? v[pseudo.value] : rep;
        return [
          carte(enLigne ? t('Tout le monde vote : tu préfères ?', 'Everyone votes: would you rather?') : t('${x['de']}, tu préfères ?', '${x['de']}, would you rather?'), violet),
          for (var o = 0; o < 2; o++) ...[
            bouton(l(duo[o]), mien == null && (enLigne || monTour) ? () => enLigne ? voter(id, o) : repondre(o) : null, mien == null ? bleu : o == mien ? vert : doux),
            if (enLigne && mien != null)
              Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text('${v.values.where((c) => c == o).length} : ${v.keys.where((k) => v[k] == o).join(', ')}', textAlign: TextAlign.center, style: st(14, clair))),
          ],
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
    final enAttente = enLigne && (!connecte || complet);
    return Scaffold(
        appBar: AppBar(
            title: Text(enLigne ? '${t('Salle', 'Room')} ${widget.code}' : t('Partie locale', 'Local game')),
            actions: [
              if (enLigne) ...[
                IconButton(
                    tooltip: t('Pause : je reviens plus tard', 'Pause: I will be back'),
                    icon: const Icon(Icons.pause_circle_outline_rounded),
                    onPressed: () => Navigator.of(context).pop()),
                IconButton(
                    tooltip: t('Fin du jeu : sauvegarder', 'End game: save'),
                    icon: const Icon(Icons.stop_circle_rounded),
                    onPressed: finirJeu),
              ],
              if (enLigne)
                IconButton(
                    tooltip: t('Copier le code', 'Copy code'),
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: widget.code!));
                      message(t('Code copié', 'Code copied'));
                    }),
              IconButton(tooltip: t('Qui doit quoi', 'Who owes what'), icon: const Icon(Icons.receipt_long_rounded), onPressed: () => aller(context, const PageDettes())),
            ],
            bottom: TabBar(controller: onglets, tabs: [
              Tab(icon: const Icon(Icons.sports_esports_rounded), text: t('Jeu', 'Game')),
              Tab(icon: const Icon(Icons.leaderboard_rounded), text: '${t('Joueurs', 'Players')} ${joueurs.length}/$maxJoueurs'),
            ])),
        body: enAttente
            ? Center(
                child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Text(
                        complet ? t('Salle complète : 10 joueurs maximum', 'Room full: 10 players maximum') : t('Connexion à la salle…', 'Joining the room…'),
                        textAlign: TextAlign.center,
                        style: st(17, clair))))
            : IndexedStack(index: onglets.index, children: [
                if (enLigne)
                  LayoutBuilder(builder: (_, b) => Column(children: [Expanded(child: ongletJeu()), discussionEnBas(b.maxHeight)]))
                else
                  ongletJeu(),
                ongletJoueurs(),
              ]));
  }

  Widget ecranFixe(List<Widget> enfants) => LayoutBuilder(
      builder: (_, b) => SizedBox.expand(
          child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                  width: b.maxWidth,
                  child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: enfants))))));

  Widget ongletJeu() {
    final x = tour;
    return ecranFixe([
      Container(
          padding: const EdgeInsets.all(14),
          decoration: verre(),
          child: Row(children: [
            avatar(actif, 24),
            const SizedBox(width: 12),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${t('TOUR', 'TURN')} ${n + 1}', style: st(11, accent).copyWith(letterSpacing: 3)),
              Text(enLigne && monTour ? t('À toi de jouer', 'Your turn') : '${t('Au tour de', 'Turn of')} $actif', style: st(18, clair)),
              if (joueurs.length > 1) Text('${t('Ensuite', 'Next')} : $creancier', style: TextStyle(color: doux, fontSize: 12)),
            ])),
          ])),
      const SizedBox(height: 14),
      if (x == null) ...menu() else ...vueTour(x),
      if (x != null && (monTour || chef)) ...[
        const SizedBox(height: 8),
        bouton(t('Tour suivant', 'Next turn'), suivant),
      ],
    ]);
  }

  Widget ongletJoueurs() {
    final scores = Map<String, dynamic>.from(etat['scores'] as Map);
    int score(String j) => ((scores[j] ?? 0) as num).toInt();
    final classement = [...joueurs]..sort((a, b) => score(b) - score(a));
    final journal = etat['journal'] as List? ?? [];
    final jeux = {'roue': t('Roue', 'Wheel'), 'defi': t('Défi', 'Dare'), 'choix': t('Tu préfères ?', 'Would you rather?'), 'question': 'Question'};
    return ListView(padding: const EdgeInsets.all(16), children: [
      titre(t('Classement', 'Ranking')),
      for (var k = 0; k < classement.length; k++)
        boite(
            Row(children: [
              SizedBox(width: 30, child: Text('${k + 1}', style: st(18, k == 0 ? dore : doux))),
              avatar(classement[k], 20),
              const SizedBox(width: 12),
              Expanded(child: Text(classement[k], style: st(15, clair))),
              if (classement[k] == actif) Padding(padding: const EdgeInsets.only(right: 10), child: Icon(Icons.play_arrow_rounded, color: accent)),
              Text('${score(classement[k])} pts', style: st(15, accent)),
            ]),
            classement[k] == actif ? accent : doux),
      if (enLigne)
        SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('À distance', 'Remote'), style: st(15, clair)),
            subtitle: Text(t('Les gages deviennent des dettes. Réglé par le créateur.', 'Dares become debts. Set by the host.'), style: TextStyle(color: doux)),
            value: etat['distance'] == true,
            onChanged: chef ? (v) => maj({'distance': v}) : null),
      titre(t('Règles', 'Rules')),
      boite(Text(
          t('• De 1 à 10 joueurs, chacun son tour.\n• Le joueur actif choisit le jeu.\n• Défi réussi : +1 point.\n• À distance, un gage devient « tu dois à » le joueur suivant.\n• Chacun peut passer un gage qui le met mal à l’aise.',
              '• 1 to 10 players, one turn each.\n• The active player picks the game.\n• Completed dare: +1 point.\n• When remote, a dare becomes a debt to the next player.\n• Anyone may skip a dare that makes them uncomfortable.'),
          style: TextStyle(color: clair, height: 1.6))),
      if (journal.isNotEmpty) titre(t('Historique', 'History')),
      for (final h in journal)
        Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text('${t('Tour', 'Turn')} ${h['n']}  ·  ${h['nom']}  ·  ${jeux[h['jeu']]}', style: TextStyle(color: doux))),
    ]);
  }

  void ouvrirChat(bool v) => setState(() {
        chatOuvert = v;
        if (v) nonLus = 0;
        if (!v) FocusScope.of(context).unfocus();
      });

  void retirer(Iterable<String> ids) => setState(() {
        final l = ids.toSet();
        effaces.addAll(l);
        discussion.removeWhere((m) => l.contains(m['id']));
      });

  /// Discussion sous le jeu : on la glisse vers le bas pour la fermer,
  /// et on balaie un message sur le côté pour l'effacer de son écran.
  Widget discussionEnBas(double hauteur) => Container(
      decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 16)]),
      child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ouvrirChat(!chatOuvert),
                onVerticalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v != 0) ouvrirChat(v < 0);
                },
                child: Column(children: [
                  Container(width: 42, height: 4, margin: const EdgeInsets.only(top: 8), decoration: BoxDecoration(color: doux.withOpacity(0.5), borderRadius: BorderRadius.circular(2))),
                  SizedBox(
                      height: 40,
                      child: Row(children: [
                        const SizedBox(width: 16),
                        Badge(isLabelVisible: nonLus > 0, label: Text('$nonLus'), child: Icon(Icons.chat_rounded, color: accent, size: 20)),
                        const SizedBox(width: 12),
                        Expanded(child: Text(t('Discussion', 'Chat'), style: st(14, clair))),
                        if (chatOuvert && discussion.isNotEmpty)
                          IconButton(
                              tooltip: t('Effacer pour moi', 'Clear for me'),
                              icon: Icon(Icons.delete_sweep_rounded, color: doux, size: 22),
                              onPressed: () => retirer([for (final m in discussion) '${m['id']}'])),
                        Icon(chatOuvert ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_up_rounded, color: doux),
                        const SizedBox(width: 14),
                      ])),
                ])),
            if (chatOuvert) ...[
              SizedBox(
                  height: (hauteur * 0.3).clamp(40.0, 210.0).toDouble(),
                  child: discussion.isEmpty
                      ? Center(child: Text(t('Écris le premier message', 'Send the first message'), style: TextStyle(color: doux)))
                      : ListView(reverse: true, padding: const EdgeInsets.symmetric(horizontal: 14), children: [
                          for (final m in discussion.reversed)
                            Dismissible(key: ValueKey(m['id']), onDismissed: (_) => retirer(['${m['id']}']), child: bulle(m)),
                        ])),
              Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: TextField(
                      controller: saisie,
                      minLines: 1,
                      maxLines: 2,
                      maxLength: 300,
                      textCapitalization: TextCapitalization.sentences,
                      autocorrect: true,
                      enableSuggestions: true,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => ecrire(),
                      decoration: InputDecoration(
                          isDense: true,
                          hintText: t('Ton message…', 'Your message…'),
                          counterText: '',
                          filled: true,
                          fillColor: fond,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                          suffixIcon: IconButton(icon: Icon(Icons.send_rounded, color: accent), onPressed: ecrire)))),
            ],
          ])));

  Widget bulle(Map<String, dynamic> m) {
    final moi = m['nom'] == pseudo.value;
    final d = DateTime.fromMillisecondsSinceEpoch((m['h'] as num).toInt());
    final heure = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return Align(
        alignment: moi ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
            constraints: const BoxConstraints(maxWidth: 290),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(color: moi ? bleu : surface, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (!moi) Text('${m['nom']}', style: st(11, accent)),
              Text('${m['msg']}', style: TextStyle(color: moi ? Colors.white : clair, fontSize: 15)),
              Text(heure, style: TextStyle(color: moi ? Colors.white70 : doux, fontSize: 10)),
            ])));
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
