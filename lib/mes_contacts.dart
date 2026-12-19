import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'compte.dart';
import 'salle.dart';

class PageContacts extends StatefulWidget {
  final String? code; // salle dans laquelle on invite, si on vient d'une salle
  const PageContacts({super.key, this.code});
  @override
  State<PageContacts> createState() => _ContactsEtat();
}

class _ContactsEtat extends State<PageContacts> {
  final recherche = TextEditingController();
  List<Map<String, dynamic>> contacts = [], trouves = [], invitations = [];
  bool chargement = true;

  String? get moi => base.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    charger();
  }

  @override
  void dispose() {
    recherche.dispose();
    super.dispose();
  }

  Future<void> charger() async {
    final uid = moi;
    if (uid == null) return;
    try {
      final liens = await base.from('fs_contacts').select('contact').eq('proprietaire', uid);
      final ids = [for (final l in liens) l['contact'] as String];
      var profils = <Map<String, dynamic>>[];
      if (ids.isNotEmpty) {
        final r = await base.from('fs_profiles').select('id,pseudo').inFilter('id', ids);
        profils = [for (final m in r) Map<String, dynamic>.from(m)];
      }
      final inv = await base.from('fs_invits_salle').select('id,code,de').eq('vers', uid);
      final deIds = [for (final m in inv) m['de'] as String];
      final noms = <String, String>{};
      if (deIds.isNotEmpty) {
        final r = await base.from('fs_profiles').select('id,pseudo').inFilter('id', deIds);
        for (final m in r) noms[m['id'] as String] = m['pseudo'] as String? ?? '?';
      }
      if (!mounted) return;
      setState(() {
        contacts = profils..sort((a, b) => '${a['pseudo']}'.compareTo('${b['pseudo']}'));
        invitations = [for (final m in inv) {...Map<String, dynamic>.from(m), 'nom': noms[m['de']] ?? '?'}];
      });
    } catch (_) {
      if (mounted) message(t('Chargement impossible', 'Could not load'));
    }
    if (mounted) setState(() => chargement = false);
  }

  Future<void> chercher() async {
    final uid = moi;
    final q = recherche.text.trim();
    if (uid == null || q.length < 2) return;
    try {
      final r = await base.from('fs_profiles').select('id,pseudo,cache').ilike('pseudo', '%$q%').neq('id', uid).order('pseudo').limit(20);
      if (!mounted) return;
      setState(() => trouves = [for (final m in r) Map<String, dynamic>.from(m)].where((m) => m['cache'] != true).toList());
    } catch (_) {
      message(t('Recherche impossible', 'Search failed'));
    }
  }

  Future<void> ajouter(Map<String, dynamic> p) async {
    final uid = moi;
    if (uid == null) return;
    try {
      await base.from('fs_contacts').insert({'proprietaire': uid, 'contact': p['id']});
      message(t('${p['pseudo']} ajouté à tes contacts', '${p['pseudo']} added to your contacts'));
      await charger();
    } catch (_) {
      message(t('Impossible d’ajouter ce contact', 'Could not add this contact'));
    }
  }

  Future<void> retirer(Map<String, dynamic> p) async {
    final uid = moi;
    if (uid == null) return;
    try {
      await base.from('fs_contacts').delete().eq('proprietaire', uid).eq('contact', p['id']);
      await charger();
    } catch (_) {
      message(t('Impossible de retirer ce contact', 'Could not remove this contact'));
    }
  }

  Future<void> inviter(Map<String, dynamic> p) async {
    final uid = moi;
    final c = widget.code;
    if (uid == null || c == null) return;
    try {
      await base.from('fs_invits_salle').insert({'code': c, 'de': uid, 'vers': p['id']});
      message(t('Invitation envoyée à ${p['pseudo']}', 'Invitation sent to ${p['pseudo']}'));
    } catch (_) {
      message(t('Invitation impossible', 'Could not invite'));
    }
  }

  Future<void> rejoindre(Map<String, dynamic> inv) async {
    try {
      await base.from('fs_invits_salle').delete().eq('id', inv['id']);
    } catch (_) {}
    if (!mounted) return;
    aller(context, PagePartie(code: inv['code'] as String));
  }

  Widget ligne(Map<String, dynamic> p, List<Widget> actions) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: avatar('${p['pseudo']}', 20.0),
      title: Text('${p['pseudo']}', style: st(16, clair)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: actions
cd ~/fun_space && cat > lib/mes_contacts.dart << 'FIN'
import 'package:flutter/material.dart';
import 'commun.dart';
import 'compte.dart';

class PageContacts extends StatefulWidget {
  final String? code;
  const PageContacts({super.key, this.code});
  @override
  State<PageContacts> createState() => _ContactsEtat();
}

class _ContactsEtat extends State<PageContacts> {
  final recherche = TextEditingController();
  List<Map<String, dynamic>> contacts = [], trouves = [];

  String? get moi => base.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    charger();
  }

  @override
  void dispose() {
    recherche.dispose();
    super.dispose();
  }

  Future<void> charger() async {
    final uid = moi;
    if (uid == null) return;
    try {
      final liens = await base.from('fs_contacts').select('contact').eq('proprietaire', uid);
      final ids = [for (final l in liens) l['contact'] as String];
      var l = <Map<String, dynamic>>[];
      if (ids.isNotEmpty) {
        final r = await base.from('fs_profiles').select('id,pseudo').inFilter('id', ids);
        l = [for (final m in r) Map<String, dynamic>.from(m)];
      }
      if (mounted) setState(() => contacts = l);
    } catch (_) {
      if (mounted) message(t('Chargement impossible', 'Could not load'));
    }
  }

  Future<void> chercher() async {
    final uid = moi;
    final q = recherche.text.trim();
    if (uid == null || q.length < 2) return;
    try {
      final r = await base.from('fs_profiles').select('id,pseudo,cache').ilike('pseudo', '%$q%').neq('id', uid).limit(20);
      if (mounted) setState(() => trouves = [for (final m in r) Map<String, dynamic>.from(m)].where((m) => m['cache'] != true).toList());
    } catch (_) {
      message(t('Recherche impossible', 'Search failed'));
    }
  }

  Future<void> ajouter(Map<String, dynamic> p) async {
    final uid = moi;
    if (uid == null) return;
    try {
      await base.from('fs_contacts').insert({'proprietaire': uid, 'contact': p['id']});
      await charger();
    } catch (_) {
      message(t('Impossible d’ajouter', 'Could not add'));
    }
  }

  Future<void> retirer(Map<String, dynamic> p) async {
    final uid = moi;
    if (uid == null) return;
    try {
      await base.from('fs_contacts').delete().eq('proprietaire', uid).eq('contact', p['id']);
      await charger();
    } catch (_) {
      message(t('Impossible de retirer', 'Could not remove'));
    }
  }

  Future<void> inviter(Map<String, dynamic> p) async {
    final uid = moi;
    final c = widget.code;
    if (uid == null || c == null) return;
    try {
      await base.from('fs_invits_salle').insert({'code': c, 'de': uid, 'vers': p['id']});
      message(t('Invitation envoyée', 'Invitation sent'));
    } catch (_) {
      message(t('Invitation impossible', 'Could not invite'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ids = {for (final c in contacts) c['id']};
    return Scaffold(
        appBar: AppBar(title: Text(t('Mes contacts', 'My contacts'))),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Text(t('MES CONTACTS', 'MY CONTACTS'), style: st(12, vert).copyWith(letterSpacing: 3)),
          const SizedBox(height: 8),
          if (contacts.isEmpty) Text(t('Aucun contact pour le moment', 'No contacts yet'), style: TextStyle(color: doux)),
          for (final c in contacts)
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: avatar('${c['pseudo']}', 20),
                title: Text('${c['pseudo']}', style: st(16, clair)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (widget.code != null) IconButton(tooltip: t('Inviter', 'Invite'), icon: const Icon(Icons.send_rounded), onPressed: () => inviter(c)),
                  IconButton(tooltip: t('Retirer', 'Remove'), icon: const Icon(Icons.person_remove_rounded), onPressed: () => retirer(c)),
                ])),
          const SizedBox(height: 24),
          Text(t('AJOUTER UN UTILISATEUR', 'ADD A USER'), style: st(12, accent).copyWith(letterSpacing: 3)),
          const SizedBox(height: 8),
          TextField(
              controller: recherche,
              autocorrect: false,
              onSubmitted: (_) => chercher(),
              decoration: InputDecoration(
                  labelText: t('Pseudo', 'Username'),
                  suffixIcon: IconButton(icon: const Icon(Icons.search_rounded), onPressed: chercher),
                  filled: true,
                  fillColor: surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)))),
          const SizedBox(height: 12),
          for (final p in trouves)
            ListTile(
                contentPadding: EdgeInsets.zero,
                leading: avatar('${p['pseudo']}', 20),
                title: Text('${p['pseudo']}', style: st(16, clair)),
                trailing: ids.contains(p['id']) ? null : TextButton(onPressed: () => ajouter(p), child: Text(t('Ajouter', 'Add')))),
        ]));
  }
}
