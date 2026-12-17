import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Aucune clé secrète ici : c'est la base qui vérifie que le compte est administrateur.
const adresse = 'https://ryxgvllnstcgcmqtyjev.supabase.co';
const cle = 'sb_publishable_c40YYKEoAdZY9njIWNbdOg_ON9qRkLr';
SupabaseClient get base => Supabase.instance.client;
final messager = GlobalKey<ScaffoldMessengerState>();

void message(String s) => messager.currentState?.showSnackBar(SnackBar(content: Text(s)));

Future<bool> essayer(Future<void> Function() f) async {
  try {
    await f();
    return true;
  } catch (e) {
    message('Erreur : $e');
    return false;
  }
}

Future<bool> confirmer(BuildContext c, String titre) async =>
    await showDialog<bool>(
        context: c,
        builder: (d) => AlertDialog(title: Text(titre), content: const Text('Cette action est définitive.'), actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annuler')),
              FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Confirmer')),
            ])) ??
    false;

String date(dynamic s) {
  final d = DateTime.tryParse('${s ?? ''}')?.toLocal();
  return d == null ? '—' : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: adresse, publishableKey: cle);
  runApp(MaterialApp(
      scaffoldMessengerKey: messager,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF7B2FFF), brightness: Brightness.dark),
      home: const Porte()));
}

class Porte extends StatefulWidget {
  const Porte({super.key});
  @override
  State<Porte> createState() => _Porte();
}

class _Porte extends State<Porte> {
  final nom = TextEditingController(), passe = TextEditingController();
  bool admin = false, attente = false;

  @override
  void initState() {
    super.initState();
    if (base.auth.currentSession != null) verifier();
  }

  Future<void> verifier() async {
    setState(() => attente = true);
    await essayer(() async {
      final ok = await base.rpc('est_admin') == true;
      if (!ok) {
        await base.auth.signOut();
        message('Ce compte n’est pas administrateur.');
      }
      admin = ok;
    });
    if (mounted) setState(() => attente = false);
  }

  Future<void> connecter() async {
    final ok = await essayer(() async {
      await base.auth.signInWithPassword(email: nom.text.trim().toLowerCase(), password: passe.text);
    });
    if (ok) await verifier();
  }

  @override
  Widget build(BuildContext context) {
    if (admin) {
      return Tableau(() async {
        await essayer(() => base.auth.signOut());
        setState(() => admin = false);
      });
    }
    return Scaffold(
        body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 40),
      const Icon(Icons.admin_panel_settings_rounded, size: 90),
      const Center(child: Text('FUN-SPACE Admin', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900))),
      const SizedBox(height: 30),
      TextField(controller: nom, autocorrect: false, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'E-mail administrateur', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      TextField(controller: passe, obscureText: true, decoration: const InputDecoration(labelText: 'Mot de passe', border: OutlineInputBorder())),
      const SizedBox(height: 16),
      FilledButton(onPressed: attente ? null : connecter, child: const Text('Entrer')),
    ])));
  }
}

class Tableau extends StatefulWidget {
  final VoidCallback sortir;
  const Tableau(this.sortir, {super.key});
  @override
  State<Tableau> createState() => _Tableau();
}

class _Tableau extends State<Tableau> {
  int i = 0, tour = 0;
  dynamic donnees;
  bool attente = true;
  String recherche = '';
  static const noms = ['Vue d’ensemble', 'Membres', 'Publications', 'Questions', 'Réglages'];
  static const sources = ['admin_stats', 'admin_membres', 'admin_publications', 'admin_questions', 'app_etat'];

  @override
  void initState() {
    super.initState();
    charger();
  }

  Future<void> charger() async {
    final demande = ++tour;
    setState(() => attente = true);
    dynamic r;
    await essayer(() async {
      r = await base.rpc(sources[i]);
    });
    if (!mounted || demande != tour) return;
    setState(() {
      donnees = r;
      attente = false;
    });
  }

  Future<void> agir(String fonction, Map<String, dynamic> p) async {
    if (await essayer(() async {
      await base.rpc(fonction, params: p);
    })) {
      message('Fait');
    }
    await charger();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(noms[i]), actions: [
        IconButton(onPressed: charger, icon: const Icon(Icons.refresh_rounded)),
        IconButton(onPressed: widget.sortir, icon: const Icon(Icons.logout_rounded)),
      ]),
      body: attente
          ? const Center(child: CircularProgressIndicator())
          : donnees == null
              ? const Center(child: Text('Chargement impossible'))
              : switch (i) {
                  0 => stats(),
                  1 => membres(),
                  2 => publications(),
                  3 => questions(),
                  _ => Reglages(Map<String, dynamic>.from(donnees as Map), charger),
                },
      bottomNavigationBar: NavigationBar(
          selectedIndex: i,
          onDestinationSelected: (n) {
            i = n;
            donnees = null;
            charger();
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Vue'),
            NavigationDestination(icon: Icon(Icons.people_rounded), label: 'Membres'),
            NavigationDestination(icon: Icon(Icons.article_rounded), label: 'Posts'),
            NavigationDestination(icon: Icon(Icons.forum_rounded), label: 'Questions'),
            NavigationDestination(icon: Icon(Icons.settings_rounded), label: 'Réglages'),
          ]));

  Widget stats() {
    final m = Map<String, dynamic>.from(donnees as Map);
    const cases = {
      'membres': ('Membres', Icons.people_rounded),
      'actifs': ('Actifs (7 jours)', Icons.bolt_rounded),
      'bannis': ('Suspendus', Icons.block_rounded),
      'publications': ('Publications', Icons.article_rounded),
      'commentaires': ('Commentaires', Icons.comment_rounded),
      'questions': ('Questions', Icons.help_rounded),
      'reponses': ('Réponses', Icons.reply_rounded),
      'votes': ('Votes', Icons.how_to_vote_rounded),
    };
    return GridView.count(crossAxisCount: 2, padding: const EdgeInsets.all(12), childAspectRatio: 1.3, children: [
      for (final e in cases.entries)
        Card(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(e.value.$2),
          Text('${m[e.key] ?? 0}', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
          Text(e.value.$1),
        ])),
    ]);
  }

  Widget membres() {
    final l = [for (final x in donnees as List) Map<String, dynamic>.from(x as Map)].where((x) => '${x['pseudo']}'.contains(recherche.toLowerCase())).toList();
    return Column(children: [
      Padding(padding: const EdgeInsets.all(12), child: TextField(onChanged: (v) => setState(() => recherche = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Chercher un membre', border: OutlineInputBorder()))),
      Expanded(
          child: ListView.builder(
              itemCount: l.length,
              itemBuilder: (_, n) {
                final x = l[n];
                final chef = x['admin'] == true, banni = x['banni'] == true;
                return ListTile(
                    leading: CircleAvatar(child: Icon(chef ? Icons.shield_rounded : banni ? Icons.block_rounded : Icons.person_rounded)),
                    title: Text('${x['pseudo']}'),
                    subtitle: Text('Inscrit ${date(x['cree'])} · vu ${date(x['vu'])} · ${x['posts']} post(s)${banni ? ' · SUSPENDU' : ''}'),
                    trailing: chef
                        ? null
                        : PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == 'ban') {
                                await agir('admin_bannir', {'p_id': x['id'], 'p_oui': !banni});
                              } else if (await confirmer(context, 'Supprimer ${x['pseudo']} et tout son contenu ?')) {
                                await essayer(() async {
                                  await base.storage.from('avatars').remove(['${x['pseudo']}.jpg']);
                                });
                                await agir('admin_supprimer_membre', {'p_id': x['id']});
                              }
                            },
                            itemBuilder: (_) => [
                                  PopupMenuItem(value: 'ban', child: Text(banni ? 'Réactiver' : 'Suspendre')),
                                  const PopupMenuItem(value: 'suppr', child: Text('Supprimer le compte')),
                                ]));
              })),
    ]);
  }

  Widget poubelle(String titre, String fonction, Map<String, dynamic> p) => IconButton(
      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
      onPressed: () async {
        if (await confirmer(context, titre)) await agir(fonction, p);
      });

  Widget publications() => ListView(children: [
        for (final p in donnees as List)
          Card(
              child: ExpansionTile(
                  title: Text('${p['texte']}'),
                  subtitle: Text('${p['auteur']} · ${date(p['created_at'])} · ${p['likes']} j’aime'),
                  trailing: poubelle('Supprimer cette publication ?', 'admin_supprimer_post', {'p_id': p['id']}),
                  children: [
                for (final c in p['com'] as List) ListTile(dense: true, title: Text('${c['texte']}'), trailing: poubelle('Supprimer ce commentaire ?', 'admin_supprimer_commentaire', {'p_id': c['id']})),
                if ((p['com'] as List).isEmpty) const ListTile(dense: true, title: Text('Aucun commentaire')),
              ])),
      ]);

  Widget questions() => ListView(children: [
        for (final q in donnees as List)
          Card(
              child: ExpansionTile(
                  title: Text('${q['texte']}'),
                  subtitle: Text('${q['pseudo']} · ${(q['reponses'] as List).length} réponse(s)'),
                  trailing: poubelle('Supprimer la question et ses réponses ?', 'admin_supprimer_question', {'p_code': q['code']}),
                  children: [
                for (final r in q['reponses'] as List) ListTile(dense: true, title: Text('${r['texte']}'), trailing: poubelle('Supprimer cette réponse ?', 'admin_supprimer_reponse', {'p_id': r['id']})),
              ])),
      ]);
}

class Reglages extends StatefulWidget {
  final Map<String, dynamic> etat;
  final Future<void> Function() recharger;
  const Reglages(this.etat, this.recharger, {super.key});
  @override
  State<Reglages> createState() => _Reglages();
}

class _Reglages extends State<Reglages> {
  late final annonce = TextEditingController(text: '${widget.etat['annonce'] ?? ''}');
  late final version = TextEditingController(text: '${widget.etat['version'] ?? 0}');
  late final lien = TextEditingController(text: '${widget.etat['lien'] ?? ''}');
  late final notes = TextEditingController(text: '${widget.etat['notes'] ?? ''}');
  late bool maintenance = widget.etat['maintenance'] == true;
  late bool obligatoire = widget.etat['obligatoire'] == true;

  Future<void> enregistrer() async {
    final url = lien.text.trim();
    if (url.isNotEmpty && !url.startsWith('https://')) {
      message('Le lien doit commencer par https://');
      return;
    }
    final ok = await essayer(() async {
      await base.rpc('admin_regler', params: {
        'p': {'annonce': annonce.text.trim(), 'maintenance': maintenance, 'version': int.tryParse(version.text.trim()) ?? 0, 'lien': url, 'notes': notes.text.trim(), 'obligatoire': obligatoire}
      });
    });
    if (ok) {
      message('Réglages enregistrés');
      await widget.recharger();
    }
  }

  Widget champ(TextEditingController c, String label, [int lignes = 1]) => Padding(
      padding: const EdgeInsets.only(bottom: 12), child: TextField(controller: c, maxLines: lignes, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder())));

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Annonce et maintenance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        champ(annonce, 'Message affiché sur l’accueil (vide = aucun)', 3),
        SwitchListTile(title: const Text('Mode maintenance'), subtitle: const Text('Bloque l’application pour tout le monde'), value: maintenance, onChanged: (v) => setState(() => maintenance = v)),
        const Divider(height: 32),
        const Text('Publier une mise à jour', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        champ(version, 'Numéro de la nouvelle version (ex. 12 pour v12)'),
        champ(lien, 'Lien https de l’APK'),
        champ(notes, 'Nouveautés (texte court)', 2),
        SwitchListTile(title: const Text('Mise à jour obligatoire'), value: obligatoire, onChanged: (v) => setState(() => obligatoire = v)),
        FilledButton.icon(onPressed: enregistrer, icon: const Icon(Icons.save_rounded), label: const Text('Enregistrer')),
      ]);
}
