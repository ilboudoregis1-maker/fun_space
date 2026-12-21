import 'wow.dart';
import 'dart:async';
import 'compte.dart' show identifiant;
import 'masques.dart';
import 'commun.dart';
import 'fond_frais.dart';
import 'dart:math';
import 'commu.dart' show PageCommu;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _sb = Supabase.instance.client;
const _palettesOnglets = <List<Color>>[
  [Color(0xFF7B2FFF), Color(0xFFF0309A), Color(0xFF22D3EE)],
  [Color(0xFF14B86A), Color(0xFF22D3EE), Color(0xFF3B82F6)],
  [Color(0xFF3B82F6), Color(0xFF9D5CFF), Color(0xFFF0309A)],
  [Color(0xFFFF8A1F), Color(0xFFF0309A), Color(0xFFFACC15)],
  [Color(0xFFF0309A), Color(0xFF7B2FFF), Color(0xFFFF8A1F)],
];
const _teintes = <Color?>[null, Color(0xFFF0309A), Color(0xFFE11D48), Color(0xFFFF5A36), Color(0xFFFF8A1F), Color(0xFFFACC15), Color(0xFF84CC16), Color(0xFF14B86A), Color(0xFF14B8A6), Color(0xFF22D3EE), Color(0xFF38BDF8), Color(0xFF3B82F6), Color(0xFF6366F1), Color(0xFF7B2FFF), Color(0xFF9D5CFF), Color(0xFFD946EF), Color(0xFFFF7AB6), Color(0xFFA16207), Color(0xFF64748B), Color(0xFF111827)];

Color get _bg {
  final c = _teintes[(memoire.getInt('fond_chat') ?? 0) % _teintes.length];
  return c == null ? fond : Color.alphaBlend(c.withOpacity(0.14), fond);
}

void _choisirFond(BuildContext context, VoidCallback apres) => showModalBottomSheet(
    context: context,
    builder: (d) => SafeArea(
        child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Fond de la discussion', style: TextStyle(color: clair, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Wrap(spacing: 14, runSpacing: 14, children: [
                for (var k = 0; k < _teintes.length; k++)
                  GestureDetector(
                      onTap: () {
                        memoire.setInt('fond_chat', k);
                        Navigator.pop(d);
                        apres();
                      },
                      child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _teintes[k] == null ? fond : Color.alphaBlend(_teintes[k]!.withOpacity(0.35), fond),
                              border: Border.all(color: clair.withOpacity(0.4), width: (memoire.getInt('fond_chat') ?? 0) == k ? 3 : 1)))),
              ]),
            ]))));
Color get _card => surface;
Color get _cyan => accent;
const _violet = Color(0xFF8B5CF6);
TextStyle get _b => TextStyle(color: clair);
TextStyle get _g => TextStyle(color: clair.withOpacity(0.6), fontSize: 12);

typedef _M = Map<String, dynamic>;

String? get _uid => _sb.auth.currentUser?.id;

String get _moi {
  final u = _sb.auth.currentUser;
  return (u?.userMetadata?['pseudo'] ?? u?.email?.split('@').first ?? 'Anonyme')
      .toString();
}

String _heure(dynamic iso) {
  final d = DateTime.tryParse('$iso')?.toLocal();
  if (d == null) return '';
  String z(int n) => n.toString().padLeft(2, '0');
  return '${z(d.day)}/${z(d.month)} ${z(d.hour)}:${z(d.minute)}';
}

void _msg(BuildContext c, String t) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));

String _code() {
  const a = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final r = Random.secure();
  return List.generate(6, (_) => a[r.nextInt(a.length)]).join();
}

Future<_M?> _chercher(String pseudo) async {
  final r = await _sb
      .from('fs_profiles')
      .select()
      .ilike('pseudo', pseudo.trim())
      .neq('id', _uid!)
      .limit(1);
  return r.isEmpty ? null : Map<String, dynamic>.from(r.first);
}

Widget _avatar(String n, {double r = 20}) => CircleAvatar(
    radius: r,
    backgroundColor: _violet,
    child: Text(n.isEmpty ? '?' : n[0].toUpperCase(),
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold)));

Widget _champ(TextEditingController c, String h) => TextField(
    controller: c,
    style: _b,
    decoration: InputDecoration(hintText: h, hintStyle: _g));

class _Composer extends StatelessWidget {
  final TextEditingController c;
  final VoidCallback onSend;
  final String hint;
  final Widget? haut;
  const _Composer(this.c, this.onSend, this.hint, {this.haut});

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Container(
          color: _card,
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (haut != null) haut!,
            Row(children: [
              Expanded(
                  child: TextField(
                controller: c,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                style: _b,
                decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: _g,
                    border: InputBorder.none),
              )),
              IconButton(
                  icon: Icon(Icons.send_rounded, color: _cyan),
                  onPressed: onSend),
            ]),
          ]),
        ),
      );
}

// ───────────────────────── PAGE PRINCIPALE ─────────────────────────

class PageCommunaute extends StatefulWidget {
  const PageCommunaute({super.key});
  @override
  State<PageCommunaute> createState() => _PCState();
}

class _PCState extends State<PageCommunaute>
    with SingleTickerProviderStateMixin {
  late final TabController _t = TabController(length: 5, vsync: this);

  @override
  void initState() {
    super.initState();
    _profil();
  }

  @override
  void didUpdateWidget(PageCommunaute o) {
    super.didUpdateWidget(o);
    _profil();
  }

  Future<void> _profil() async {
    if (_uid == null) return;
    try {
      await _sb.from('fs_profiles').upsert({'id': _uid, 'pseudo': _moi});
    } catch (_) {}
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

    @override
  Widget build(BuildContext context) {
    if (_uid == null) return const PageCommu();
    return Stack(children: [
      Positioned.fill(child: FondFrais(palettes: _palettesOnglets, page: _t.animation)),
      Column(children: [
        OngletsFrais(controller: _t, items: [
          (Icons.public_rounded, t('Public', 'Public'), const Color(0xFF7B2FFF)),
          (Icons.diversity_3_rounded, t('Communautés', 'Communities'), const Color(0xFF14B86A)),
          (Icons.chat_bubble_rounded, 'Messages', const Color(0xFF3B82F6)),
          (Icons.groups_rounded, t('Membres', 'Members'), const Color(0xFFFF8A1F)),
          (Icons.auto_awesome_rounded, 'Wow', const Color(0xFFF0309A)),
        ]),
        Expanded(child: TabBarView(controller: _t, children: [PageCommu(), _Communautes(), _Messages(), const _Membres(), const PageWow()])),
      ]),
    ]);
  }
}

// ───────────────────────── FIL DE PUBLICATIONS ─────────────────────────

class FilPosts extends StatefulWidget {
  final String space;
  const FilPosts(this.space, {super.key});
  @override
  State<FilPosts> createState() => _FPState();
}

class _FPState extends State<FilPosts> {
  final _c = TextEditingController();
  late final Stream<List<_M>> _s = _sb
      .from('fs_posts')
      .stream(primaryKey: ['id'])
      .eq('space', widget.space)
      .order('created_at', ascending: false);

  Future<void> _envoyer() async {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    _c.clear();
    try {
      await _sb.from('fs_posts').insert({
        'space': widget.space,
        'author_id': _uid,
        'author_name': _moi,
        'content': t,
      });
    } catch (e) {
      if (mounted) _msg(context, 'Erreur : $e');
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        Expanded(
          child: StreamBuilder<List<_M>>(
            stream: _s,
            builder: (ctx, s) {
              if (s.hasError) {
                return Center(
                    child: Text('Erreur : ${s.error}', style: _g));
              }
              if (!s.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final all = s.data!;
              final racines =
                  all.where((p) => p['parent_id'] == null).toList();
              if (racines.isEmpty) {
                return Center(
                    child: Text('Aucune publication. Lance la discussion !',
                        style: _g));
              }
              return ListView.builder(
                itemCount: racines.length,
                itemBuilder: (_, i) {
                  final p = racines[i];
                  final nb =
                      all.where((r) => r['parent_id'] == p['id']).length;
                  return Masquable('fs_posts:${p['id']}', _PostTuile(
                      p,
                      nb,
                      () => Navigator.push(
                          ctx,
                          MaterialPageRoute(
                              builder: (_) => PageFil(p)))));
                },
              );
            },
          ),
        ),
        _Composer(_c, _envoyer, 'Quoi de neuf ?'),
      ]);
}

Future<void> _supprimer(BuildContext context, String table, dynamic id) async {
  final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
            title: const Text('Supprimer ?'),
            content: const Text('Cette action est définitive.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annuler')),
              FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Supprimer')),
            ],
          ));
  if (ok != true) return;
  try {
    if (table == 'fs_posts') {
      try {
        await _sb.from(table).delete().eq('parent_id', id);
      } catch (_) {}
    }
    final r = await _sb.from(table).delete().eq('id', id).select();
    if (r.isEmpty && context.mounted) _msg(context, 'Suppression refusée (règle Supabase à ajouter)');
  } catch (e) {
    if (context.mounted) _msg(context, 'Erreur : $e');
  }
}

class _PostTuile extends StatelessWidget {
  final _M p;
  final int nb;
  final VoidCallback onTap;
  const _PostTuile(this.p, this.nb, this.onTap);

  @override
  Widget build(BuildContext context) => Apparait(_corps(context));

  Widget _corps(BuildContext context) {
    final nom = '${p['author_name']}';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: verre(accent),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          onLongPress: () => p['author_id'] == _uid ? _supprimer(context, 'fs_posts', p['id']) : masquer(context, 'fs_posts:${p['id']}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [accent, rose])),
                  child: _avatar(nom, r: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nom, style: st(15, clair)),
                  Text(_heure(p['created_at']), style: TextStyle(color: doux, fontSize: 12)),
                ])),
              ]),
              const SizedBox(height: 12),
              Text('${p['content']}', style: TextStyle(color: sombre.value ? Colors.white : const Color(0xFF1F1B3A), fontSize: 15, height: 1.4)),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: accent.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.chat_bubble_outline_rounded, size: 15, color: accent),
                    const SizedBox(width: 6),
                    Text(nb == 0 ? t('Répondre', 'Reply') : '$nb ${t('réponse', 'reply')}${nb > 1 ? 's' : ''}',
                        style: TextStyle(color: accent, fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── DISCUSSION / DÉBAT ─────────────────────────

class PageFil extends StatefulWidget {
  final _M post;
  const PageFil(this.post, {super.key});
  @override
  State<PageFil> createState() => _PFState();
}

class _PFState extends State<PageFil> {
  final _c = TextEditingController();
  String? _cible;
  late final Stream<List<_M>> _s = _sb
      .from('fs_posts')
      .stream(primaryKey: ['id'])
      .eq('space', '${widget.post['space']}')
      .order('created_at', ascending: true);

  Future<void> _envoyer() async {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    final texte = _cible != null ? '@$_cible $t' : t;
    _c.clear();
    setState(() => _cible = null);
    try {
      await _sb.from('fs_posts').insert({
        'space': widget.post['space'],
        'parent_id': widget.post['id'],
        'author_id': _uid,
        'author_name': _moi,
        'content': texte,
      });
    } catch (e) {
      if (mounted) _msg(context, 'Erreur : $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
            backgroundColor: _bg,
            foregroundColor: Colors.white,
            title: const Text('Discussion')),
        body: Column(children: [
          Expanded(
            child: StreamBuilder<List<_M>>(
              stream: _s,
              builder: (ctx, s) {
                final rep = (s.data ?? [])
                    .where((r) => r['parent_id'] == widget.post['id'])
                    .toList();
                return ListView(children: [
                  _PostTuile(widget.post, rep.length, () {}),
                  Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text('Réponses', style: _g)),
                  for (final r in rep)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 4, 12, 4),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: _card,
                            borderRadius: BorderRadius.circular(14)),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                _avatar('${r['author_name']}', r: 13),
                                const SizedBox(width: 8),
                                Text('${r['author_name']}',
                                    style: _b.copyWith(
                                        fontWeight: FontWeight.bold)),
                                const Spacer(),
                                Text(_heure(r['created_at']), style: _g),
                              ]),
                              SizedBox(height: 8),
                              Text('${r['content']}', style: _b),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                    onPressed: () => setState(
                                        () => _cible = '${r['author_name']}'),
                                    child: Text('Répondre',
                                        style: TextStyle(color: _cyan))),
                              ),
                            ]),
                      ),
                    ),
                  const SizedBox(height: 16),
                ]);
              },
            ),
          ),
          _Composer(
            _c,
            _envoyer,
            'Ta réponse…',
            haut: _cible == null
                ? null
                : Row(children: [
                    Expanded(
                        child: Text('Réponse à @$_cible',
                            style: TextStyle(color: _cyan))),
                    IconButton(
                        icon: const Icon(Icons.close,
                            size: 18, color: Colors.white54),
                        onPressed: () => setState(() => _cible = null)),
                  ]),
          ),
        ]),
      );
}

// ───────────────────────── COMMUNAUTÉS ─────────────────────────

class _Communautes extends StatefulWidget {
  const _Communautes();
  @override
  State<_Communautes> createState() => _CState();
}

class _CState extends State<_Communautes> {
  late Future<List<dynamic>> _f = _charger();

  Future<List<dynamic>> _charger() async {
    final m = await _sb
        .from('fs_members')
        .select('fs_communities(*)')
        .eq('user_id', _uid!);
    final inv = await _sb
        .from('fs_invitations')
        .select('id, from_name, fs_communities(name)')
        .eq('to_user', _uid!)
        .eq('status', 'pending');
    return [m, inv];
  }

  void _maj() => setState(() {
        _f = _charger();
      });

  Future<void> _repondre(dynamic id, bool ok) async {
    try {
      await _sb.rpc('repondre_invitation', params: {'inv': id, 'ok': ok});
      _maj();
    } catch (e) {
      if (mounted) _msg(context, 'Erreur : $e');
    }
  }

  Future<void> _creer() async {
    final n = TextEditingController(), d = TextEditingController();
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              backgroundColor: _card,
              title: Text('Nouvelle communauté', style: _b),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                _champ(n, 'Nom'),
                _champ(d, 'Description'),
              ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Annuler')),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Créer')),
              ],
            ));
    if (ok != true || n.text.trim().isEmpty) return;
    try {
      final c = await _sb
          .from('fs_communities')
          .insert({
            'name': n.text.trim(),
            'description': d.text.trim(),
            'owner_id': _uid,
            'code': _code(),
          })
          .select()
          .single();
      await _sb.from('fs_members').insert(
          {'community_id': c['id'], 'user_id': _uid, 'role': 'owner'});
      _maj();
    } catch (e) {
      if (mounted) _msg(context, 'Erreur : $e');
    }
  }

  Future<void> _rejoindre() async {
    final k = TextEditingController();
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              backgroundColor: _card,
              title: Text('Rejoindre avec un code', style: _b),
              content: _champ(k, 'Code (6 caractères)'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Annuler')),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Rejoindre')),
              ],
            ));
    if (ok != true || k.text.trim().isEmpty) return;
    try {
      await _sb.rpc('rejoindre_par_code', params: {'p_code': k.text.trim()});
      _maj();
    } catch (e) {
      if (mounted) _msg(context, 'Code invalide ou erreur');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: Column(mainAxisSize: MainAxisSize.min, children: [
          FloatingActionButton.small(
              heroTag: 'fs_code',
              backgroundColor: _card,
              onPressed: _rejoindre,
              child: Icon(Icons.vpn_key_rounded, color: _cyan)),
          const SizedBox(height: 10),
          FloatingActionButton(
              heroTag: 'fs_new',
              backgroundColor: _violet,
              onPressed: _creer,
              child: const Icon(Icons.group_add_rounded, color: Colors.white)),
        ]),
        body: FutureBuilder<List<dynamic>>(
          future: _f,
          builder: (ctx, s) {
            if (s.hasError) {
              return Center(child: Text('Erreur : ${s.error}', style: _g));
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final membres = s.data![0] as List;
            final invs = s.data![1] as List;
            return RefreshIndicator(
              onRefresh: () async => _maj(),
              child: ListView(padding: const EdgeInsets.only(bottom: 140), children: [
                for (final i in invs)
                  Card(
                    color: _card,
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: Icon(Icons.mail_rounded, color: _cyan),
                      title: Text(
                          'Invitation : ${i['fs_communities']?['name'] ?? ''}',
                          style: _b),
                      subtitle: Text('de ${i['from_name'] ?? ''}', style: _g),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                            icon: const Icon(Icons.check_circle,
                                color: Colors.greenAccent),
                            onPressed: () => _repondre(i['id'], true)),
                        IconButton(
                            icon: const Icon(Icons.cancel,
                                color: Colors.redAccent),
                            onPressed: () => _repondre(i['id'], false)),
                      ]),
                    ),
                  ),
                if (membres.isEmpty && invs.isEmpty)
                  Padding(
                      padding: const EdgeInsets.all(40),
                      child: Center(
                          child: Text(
                              'Crée une communauté ou rejoins-en une avec un code.',
                              textAlign: TextAlign.center,
                              style: _g))),
                for (final m in membres)
                  if (m['fs_communities'] != null)
                    _tuileCom(ctx, Map<String, dynamic>.from(m['fs_communities'])),
              ]),
            );
          },
        ),
      );

  Widget _tuileCom(BuildContext ctx, _M c) => Apparait(_tuileCom0(ctx, c));

  Widget _tuileCom0(BuildContext ctx, _M c) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: verre(violet),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => _PageCom(c))).then((_) => _maj()),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                _avatar('${c['name']}', r: 22),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${c['name']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: st(16, clair)),
                  const SizedBox(height: 2),
                  Text('${c['description'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: doux, fontSize: 13)),
                ])),
                Icon(Icons.chevron_right_rounded, color: doux),
              ]),
            ),
          ),
        ),
      );
}

class _PageCom extends StatelessWidget {
  final _M c;
  const _PageCom(this.c);

  void _info(BuildContext ctx) {
    final inv = TextEditingController();
    final owner = c['owner_id'] == _uid;
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: _card,
      builder: (b) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.of(b).viewInsets.bottom),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${c['name']}',
                  style: _b.copyWith(fontSize: 20, fontWeight: FontWeight.bold)),
              if ('${c['description'] ?? ''}'.isNotEmpty)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('${c['description']}', style: _g)),
              const SizedBox(height: 16),
              Row(children: [
                Text('Code : ', style: _b),
                SelectableText('${c['code']}',
                    style: _b.copyWith(
                        color: _cyan,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                        fontSize: 18)),
                const Spacer(),
                IconButton(
                    icon: Icon(Icons.copy_rounded, color: _cyan),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: '${c['code']}'));
                      _msg(b, 'Code copié');
                    }),
              ]),
              if (owner)
                Row(children: [
                  Expanded(child: _champ(inv, 'Inviter par pseudo')),
                  IconButton(
                      icon: Icon(Icons.person_add_rounded, color: _cyan),
                      onPressed: () async {
                        try {
                          final p = await _chercher(inv.text);
                          if (p == null) {
                            if (b.mounted) _msg(b, 'Pseudo introuvable');
                            return;
                          }
                          await _sb.from('fs_invitations').insert({
                            'community_id': c['id'],
                            'to_user': p['id'],
                            'from_name': _moi,
                          });
                          inv.clear();
                          if (b.mounted) _msg(b, 'Invitation envoyée');
                        } catch (e) {
                          if (b.mounted) _msg(b, 'Erreur : $e');
                        }
                      }),
                ]),
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                label: const Text('Quitter la communauté',
                    style: TextStyle(color: Colors.redAccent)),
                onPressed: () async {
                  try {
                    await _sb
                        .from('fs_members')
                        .delete()
                        .eq('community_id', c['id'])
                        .eq('user_id', _uid!);
                    if (b.mounted) Navigator.pop(b);
                    if (ctx.mounted) Navigator.pop(ctx);
                  } catch (e) {
                    if (b.mounted) _msg(b, 'Erreur : $e');
                  }
                },
              ),
            ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          foregroundColor: Colors.white,
          title: Text('${c['name']}'),
          actions: [
            IconButton(
                icon: const Icon(Icons.info_outline_rounded),
                onPressed: () => _info(context)),
          ],
        ),
        body: FilPosts('${c['id']}'),
      );
}

// ───────────────────────── MESSAGES PRIVÉS ─────────────────────────

class PageMembres extends StatelessWidget {
  const PageMembres({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Membres')), body: const _Membres());
}

class _Membres extends StatefulWidget {
  const _Membres();
  @override
  State<_Membres> createState() => _MbState();
}

class _MbState extends State<_Membres> {
  final _k = TextEditingController();
  List<Map<String, dynamic>> _tous = [];
  bool _charge = true, _erreur = false, _cache = false;

  @override
  void initState() {
    super.initState();
    _lire();
  }

  Future<void> _lire() async {
    try {
      final r = await _sb.from('fs_profiles').select('id,pseudo,cache').order('pseudo');
      final moi = _sb.auth.currentUser?.id;
      final l = [for (final x in r) Map<String, dynamic>.from(x as Map)];
      if (!mounted) return;
      setState(() {
        _tous = l;
        _cache = l.any((x) => '${x['id']}' == moi && x['cache'] == true);
        _charge = false;
        _erreur = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _charge = false;
          _erreur = true;
        });
      }
    }
  }

  Future<void> _bascule(bool visible) async {
    final moi = _sb.auth.currentUser?.id;
    if (moi == null) return;
    try {
      await _sb.from('fs_profiles').update({'cache': !visible}).eq('id', moi);
    } catch (_) {}
    _lire();
  }

  Widget _photo(String nom) {
    final url = _sb.storage.from('avatars').getPublicUrl('${Uri.encodeComponent(identifiant(nom))}.jpg');
    final lettre = Center(child: Text(nom.isEmpty ? '?' : nom[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)));
    return Container(
        width: 52,
        height: 52,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFFE11D72)])),
        child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => lettre, loadingBuilder: (c, w, pr) => pr == null ? w : lettre));
  }

  @override
  Widget build(BuildContext context) {
    final doux = Theme.of(context).colorScheme.onSurface.withOpacity(0.6);
    final q = _k.text.trim().toLowerCase();
    final moi = _sb.auth.currentUser?.id;
    final l = _tous.where((x) => '${x['id']}' != moi && '${x['pseudo']}'.toLowerCase().contains(q)).toList();
    if (_charge) return const Center(child: CircularProgressIndicator());
    if (_erreur) {
      return Center(
          child: TextButton.icon(
              onPressed: () {
                setState(() => _charge = true);
                _lire();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Impossible de charger les membres. Réessayer')));
    }
    return RefreshIndicator(
        onRefresh: _lire,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7B2FFF), Color(0xFFE11D72)])),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [const Icon(Icons.public_rounded, color: Colors.white, size: 30), const SizedBox(width: 10), Text('Les membres', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold))]),
                const SizedBox(height: 6),
                Text('${_tous.length} personne(s) sur Fun Space', style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ])),
          const SizedBox(height: 12),
          SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Apparaître dans la recherche', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Si tu te masques, tu ne vois plus les autres non plus.'),
              value: !_cache,
              onChanged: _bascule),
          if (_cache)
            Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('Tu es invisible\nRéactive l\'option ci-dessus pour voir les membres.', textAlign: TextAlign.center, style: TextStyle(color: doux, fontSize: 16))))
          else ...[
            TextField(
                controller: _k,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                    filled: true, fillColor: const Color(0xFF7B2FFF).withOpacity(0.08), border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none), hintText: 'Rechercher un membre…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: q.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _k.clear();
                              setState(() {});
                            }))),
            const SizedBox(height: 8),
            if (l.isEmpty) Padding(padding: const EdgeInsets.all(40), child: Center(child: Text('Aucun membre trouvé', style: TextStyle(color: doux)))),
            for (final m in l)
              Apparait(Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF7B2FFF).withOpacity(0.35), width: 1.5), boxShadow: [BoxShadow(color: const Color(0xFF7B2FFF).withOpacity(0.18), blurRadius: 14, offset: const Offset(0, 5))]),
                  child: ListTile(
                  leading: _photo('${m['pseudo']}'),
                  title: Text('${m['pseudo']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Toucher pour envoyer un message'),
                  trailing: Container(padding: const EdgeInsets.all(9), decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFFE11D72)])), child: const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 18)),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PageDM('${m['id']}', '${m['pseudo']}')))))),
          ],
        ]));
  }
}

class _Messages extends StatefulWidget {
  const _Messages();
  @override
  State<_Messages> createState() => _MState();
}

class _MState extends State<_Messages> {
  Future<void> _supprimerConv(BuildContext ctx, String peer, String nom) async {
    final ok = await showDialog<bool>(
        context: ctx,
        builder: (d) => AlertDialog(
              backgroundColor: _card,
              title: Text('Supprimer la conversation ?', style: _b),
              content: Text('Tous les messages avec $nom seront supprimés.', style: _g),
              actions: [
                TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annuler')),
                FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Supprimer')),
              ],
            ));
    if (ok != true) return;
    try {
      await _sb.from('fs_messages').delete().or('and(sender_id.eq.$_uid,receiver_id.eq.$peer),and(sender_id.eq.$peer,receiver_id.eq.$_uid)');
      if (mounted) _rafraichir();
    } catch (e) {
      if (mounted) _msg(context, 'Erreur : $e');
    }
  }

  String _q = ''; // conv_v2
  Stream<List<_M>> _s = _sb
      .from('fs_messages')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false);

  void _rafraichir() => setState(() {
        _s = _sb.from('fs_messages').stream(primaryKey: ['id']).order('created_at', ascending: false);
      });

  Future<void> _nouveau() async {
    final k = TextEditingController();
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              backgroundColor: _card,
              title: Text('Nouveau message', style: _b),
              content: _champ(k, 'Pseudo exact'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Annuler')),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Ouvrir')),
              ],
            ));
    if (ok != true || k.text.trim().isEmpty) return;
    try {
      final p = await _chercher(k.text);
      if (!mounted) return;
      if (p == null) {
        _msg(context, 'Pseudo introuvable');
        return;
      }
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => PageDM('${p['id']}', '${p['pseudo']}'))).then((_) { if (mounted) _rafraichir(); });
    } catch (e) {
      if (mounted) _msg(context, 'Erreur : $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton(
            backgroundColor: _violet,
            onPressed: _nouveau,
            child: const Icon(Icons.edit_rounded, color: Colors.white)),
        body: StreamBuilder<List<_M>>(
          stream: _s,
          builder: (ctx, s) {
            if (s.hasError) {
              return Center(child: Text('Erreur : ${s.error}', style: _g));
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final conv = <String, _M>{};
            for (final m in s.data!) {
              final peer = '${m['sender_id'] == _uid ? m['receiver_id'] : m['sender_id']}';
              conv.putIfAbsent(peer, () => m);
            }
            if (conv.isEmpty) {
              return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                Flotte(Icon(Icons.forum_rounded, size: 64, color: _violet)),
                const SizedBox(height: 14),
                Text('Aucune conversation', style: _b.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Appuie sur le crayon pour écrire à quelqu’un', style: _g.copyWith(fontSize: 13)),
              ]));
            }
            final nonLus = <String, int>{};
            for (final m in s.data!) {
              if (m['receiver_id'] == _uid && m.containsKey('read_at') && m['read_at'] == null) {
                nonLus['${m['sender_id']}'] = (nonLus['${m['sender_id']}'] ?? 0) + 1;
              }
            }
            final liste = conv.entries.where((e) {
              final m = e.value;
              final moi = m['sender_id'] == _uid;
              final nom = '${moi ? m['receiver_name'] : m['sender_name']}';
              return nom.toLowerCase().contains(_q.toLowerCase());
            }).toList();
            return ListView(padding: const EdgeInsets.only(bottom: 90), children: [
              Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                  child: Container(
                      decoration: verre(_violet),
                      child: TextField(
                          onChanged: (v) => setState(() => _q = v),
                          style: _b,
                          decoration: InputDecoration(
                              hintText: 'Rechercher une conversation',
                              hintStyle: _g.copyWith(fontSize: 14),
                              prefixIcon: Icon(Icons.search_rounded, color: _violet),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 14))))),
              if (liste.isEmpty)
                Padding(padding: const EdgeInsets.only(top: 60), child: Center(child: Text('Aucun résultat', style: _g))),
              for (var i = 0; i < liste.length; i++)
                Builder(builder: (_) {
                  final e = liste[i];
                  final m = e.value;
                  final moi = m['sender_id'] == _uid;
                  final nom = '${moi ? m['receiver_name'] : m['sender_name']}';
                  final n = nonLus[e.key] ?? 0;
                  return Apparait(
                      delai: min(i, 6) * 70,
                      Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: verre(_violet),
                          child: Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                leading: Container(
                                    padding: const EdgeInsets.all(2.5),
                                    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFFF0309A), Color(0xFFFF8A1F)])),
                                    child: _avatar(nom, r: 22)),
                                title: Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: _b.copyWith(fontWeight: FontWeight.w800, fontSize: 16)),
                                subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Text('${moi ? 'Toi : ' : ''}${m['content']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: _g.copyWith(fontSize: 13))),
                                trailing: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Text(_heure(m['created_at']).split(' ').last, style: _g.copyWith(fontSize: 11, color: n > 0 ? _violet : null)),
                                  if (n > 0)
                                    Container(
                                        margin: const EdgeInsets.only(top: 5),
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFFF0309A)]), borderRadius: BorderRadius.circular(10)),
                                        child: Text('$n', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800))),
                                ]),
                                onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => PageDM(e.key, nom))).then((_) {
                                  if (mounted) _rafraichir();
                                }),
                                onLongPress: () => _supprimerConv(ctx, e.key, nom),
                              ))));
                }),
            ]);
          },
        ),
      );
}

class PageDM extends StatefulWidget {
  final String peerId, peerName;
  const PageDM(this.peerId, this.peerName, {super.key});
  @override
  State<PageDM> createState() => _DMState();
}

class _DMState extends State<PageDM> {
  final _c = TextEditingController();
  late final Stream<List<_M>> _s = _sb
      .from('fs_messages')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false);
  RealtimeChannel? _canal;
  Timer? _finEcrit;
  bool _ecrit = false, _luEnCours = false, _luDesactive = false;
  DateTime _dernierEcrit = DateTime(2000);
  Map<String, String>? _rep;

  @override
  void initState() {
    super.initState();
    final ids = [_uid ?? '', widget.peerId]..sort();
    final c = _sb.channel('dmt-${ids.join('-')}');
    c.onBroadcast(
        event: 'ecrit',
        callback: (p) {
          final d = p['payload'] is Map ? p['payload'] as Map : p;
          if ('${d['de']}' != widget.peerId) return;
          _finEcrit?.cancel();
          if (mounted) setState(() => _ecrit = true);
          _finEcrit = Timer(const Duration(seconds: 3), () {
            if (mounted) setState(() => _ecrit = false);
          });
        }).subscribe();
    _canal = c;
    _c.addListener(_surEcriture);
  }

  @override
  void dispose() {
    _finEcrit?.cancel();
    _c.removeListener(_surEcriture);
    final c = _canal;
    if (c != null) _sb.removeChannel(c);
    _c.dispose();
    super.dispose();
  }

  void _surEcriture() {
    if (_c.text.trim().isEmpty) return;
    final n = DateTime.now();
    if (n.difference(_dernierEcrit).inMilliseconds < 1800) return;
    _dernierEcrit = n;
    _canal?.sendBroadcastMessage(event: 'ecrit', payload: {'de': _uid});
  }

  Future<void> _marquerLus(List<_M> l) async {
    if (_luEnCours || _luDesactive) return;
    final aLire = l.any((m) => m['sender_id'] == widget.peerId && m.containsKey('read_at') && m['read_at'] == null);
    if (!aLire) return;
    _luEnCours = true;
    try {
      await _sb.rpc('dm_lu', params: {'p_peer': widget.peerId});
    } catch (_) {
      _luDesactive = true;
    } finally {
      _luEnCours = false;
    }
  }

  Future<void> _reagir(_M m, String e) async {
    try {
      await _sb.rpc('dm_reagir', params: {'p_id': '${m['id']}', 'p_emoji': e});
    } catch (_) {
      if (mounted) _msg(context, 'Réaction impossible : le SQL n’a pas encore été ajouté dans Supabase');
    }
  }

  void _repondre(_M m, bool moi) {
    HapticFeedback.selectionClick();
    setState(() => _rep = {'id': '${m['id']}', 'nom': moi ? 'Toi' : widget.peerName, 'texte': '${m['content']}'});
  }

  Future<void> _sanction(BuildContext ctx) async {
    try {
      final deja = await _sb.from('fs_sanctions').select('target_id').eq('from_id', _uid!).eq('target_id', widget.peerId);
      final actif = (deja as List).isNotEmpty;
      if (!ctx.mounted) return;
      final ok = await showDialog<bool>(
          context: ctx,
          builder: (d) => AlertDialog(
                backgroundColor: _card,
                title: Text(actif ? 'Lever la sanction ?' : 'Sanctionner ${widget.peerName} ?', style: _b),
                content: Text(actif ? '${widget.peerName} pourra de nouveau t’écrire et réagir à tes publications.' : '${widget.peerName} ne pourra plus t’écrire ni réagir à tes publications.', style: _g),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Annuler')),
                  FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(actif ? 'Lever' : 'Sanctionner')),
                ],
              ));
      if (ok != true) return;
      if (actif) {
        await _sb.from('fs_sanctions').delete().eq('from_id', _uid!).eq('target_id', widget.peerId);
      } else {
        await _sb.from('fs_sanctions').insert({'from_id': _uid, 'target_id': widget.peerId});
      }
      if (mounted) _msg(context, actif ? 'Sanction levée' : 'Personne sanctionnée');
    } catch (e) {
      if (mounted) _msg(context, 'Erreur : $e');
    }
  }

  Future<void> _envoyer() async {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    try {
      final s = await _sb.from('fs_sanctions').select('from_id').eq('from_id', widget.peerId).eq('target_id', _uid!);
      if ((s as List).isNotEmpty) {
        if (mounted) _msg(context, 'Tu ne peux plus écrire à cette personne');
        return;
      }
    } catch (_) {}
    _c.clear();
    final rep = _rep;
    if (rep != null) setState(() => _rep = null);
    final corps = {
      'sender_id': _uid,
      'receiver_id': widget.peerId,
      'sender_name': _moi,
      'receiver_name': widget.peerName,
      'content': t,
    };
    try {
      try {
        await _sb.from('fs_messages').insert({
          ...corps,
          if (rep != null) ...{'reply_to': rep['id'], 'reply_text': rep['texte'], 'reply_name': rep['nom']},
        });
      } catch (_) {
        if (rep == null) rethrow;
        await _sb.from('fs_messages').insert(corps);
      }
    } catch (e) {
      if (mounted) _msg(context, 'Erreur : $e');
    }
  }

  void _menuMessage(BuildContext ctx, _M m, bool moi) {
    showModalBottomSheet(
        context: ctx,
        backgroundColor: _card,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (d) => SafeArea(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: 8),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 6),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    for (final e in ['❤️', '😂', '👍', '😮', '😢', '🙏'])
                      Presse(
                          onTap: () {
                            Navigator.pop(d);
                            _reagir(m, e);
                          },
                          child: Padding(padding: const EdgeInsets.all(6), child: Text(e, style: const TextStyle(fontSize: 30)))),
                  ])),
              ListTile(
                  leading: Icon(Icons.reply_rounded, color: _violet),
                  title: Text('Répondre', style: _b),
                  onTap: () {
                    Navigator.pop(d);
                    _repondre(m, moi);
                  }),
              ListTile(
                  leading: Icon(Icons.copy_rounded, color: _violet),
                  title: Text('Copier le message', style: _b),
                  onTap: () {
                    Navigator.pop(d);
                    Clipboard.setData(ClipboardData(text: '${m['content']}'));
                    _msg(ctx, 'Message copié');
                  }),
              ListTile(
                  leading: Icon(moi ? Icons.delete_outline_rounded : Icons.visibility_off_rounded, color: _violet),
                  title: Text(moi ? 'Supprimer le message' : 'Masquer le message', style: _b),
                  onTap: () {
                    Navigator.pop(d);
                    if (moi) {
                      _supprimer(ctx, 'fs_messages', m['id']);
                    } else {
                      masquer(ctx, 'fs_messages:${m['id']}');
                    }
                  }),
              const SizedBox(height: 8),
            ])));
  }

  Widget _citation(_M m, bool moi) => Container(
      margin: const EdgeInsets.only(bottom: 6),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: Colors.black.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
      child: IntrinsicHeight(
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(width: 3, color: moi ? Colors.white : _violet),
        Flexible(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text('${m['reply_name']}', style: TextStyle(color: moi ? Colors.white : _violet, fontSize: 11.5, fontWeight: FontWeight.w800)),
                  Text('${m['reply_text']}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: moi ? Colors.white70 : clair.withOpacity(0.7), fontSize: 12.5)),
                ]))),
      ])));

  Widget _reactions(_M m, bool moi) {
    final rx = m['reactions'] is Map ? m['reactions'] as Map : const {};
    if (rx.isEmpty) return const SizedBox.shrink();
    final liste = rx.values.map((e) => '$e').toList();
    final texte = liste.toSet().join() + (liste.length > 1 ? ' ${liste.length}' : '');
    return Align(
        alignment: moi ? Alignment.centerRight : Alignment.centerLeft,
        child: Transform.translate(
            offset: const Offset(0, -6),
            child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(12), border: Border.all(color: _violet.withOpacity(0.35))),
                child: Text(texte, style: const TextStyle(fontSize: 13)))));
  }

  Widget _coches(_M m) {
    final vu = m['read_at'] != null;
    return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Icon(vu ? Icons.done_all_rounded : Icons.done_rounded, size: 14, color: vu ? const Color(0xFF67E8F9) : Colors.white70));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          elevation: 0,
          foregroundColor: clair,
          titleSpacing: 0,
          title: Row(children: [
            Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFFF0309A)])),
                child: _avatar(widget.peerName, r: 16)),
            const SizedBox(width: 10),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.peerName, style: _b.copyWith(fontWeight: FontWeight.w800, fontSize: 16), overflow: TextOverflow.ellipsis),
              AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (w, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a), child: w)),
                  child: Text(_ecrit ? 'écrit…' : 'Discussion privée',
                      key: ValueKey(_ecrit), style: _g.copyWith(fontSize: 11, color: _ecrit ? const Color(0xFF34D399) : null, fontWeight: _ecrit ? FontWeight.w700 : null))),
            ])),
          ]),
          actions: [
            IconButton(tooltip: 'Sanctionner', icon: const Icon(Icons.gavel_rounded), onPressed: () => _sanction(context)),
            IconButton(tooltip: 'Fond', icon: const Icon(Icons.palette_outlined), onPressed: () => _choisirFond(context, () => setState(() {}))),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_bg, Color.lerp(_bg, _violet, 0.12)!, _bg])),
          child: Column(children: [
          Expanded(
            child: StreamBuilder<List<_M>>(
              stream: _s,
              builder: (ctx, s) {
                final l = (s.data ?? []).where((m) =>
                    (m['sender_id'] == _uid && m['receiver_id'] == widget.peerId) ||
                    (m['sender_id'] == widget.peerId && m['receiver_id'] == _uid)).toList();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _marquerLus(l);
                });
                if (l.isEmpty) {
                  return Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Flotte(Icon(Icons.waving_hand_rounded, size: 52, color: _violet)),
                    const SizedBox(height: 12),
                    Text('Dis bonjour à ${widget.peerName}', style: _g),
                  ]));
                }
                final deca = _ecrit ? 1 : 0;
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  itemCount: l.length + deca,
                  itemBuilder: (_, i) {
                    if (_ecrit && i == 0) {
                      return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                              margin: const EdgeInsets.only(top: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(20), border: Border.all(color: _violet.withOpacity(0.18))),
                              child: const _Points()));
                    }
                    final k = i - deca;
                    final m = l[k];
                    final moi = m['sender_id'] == _uid;
                    final avant = k + 1 < l.length ? l[k + 1] : null;
                    final apres = k > 0 ? l[k - 1] : null;
                    final memeAvant = avant != null && avant['sender_id'] == m['sender_id'] && _memeJour(avant['created_at'], m['created_at']);
                    final memeApres = apres != null && apres['sender_id'] == m['sender_id'] && _memeJour(apres['created_at'], m['created_at']);
                    final nouveauJour = avant == null || !_memeJour(avant['created_at'], m['created_at']);
                    final texte = '${m['content']}'.trim();
                    final gros = _soloEmoji(texte);
                    final large = MediaQuery.of(context).size.width * 0.78;
                    final cite = m['reply_text'] != null && '${m['reply_text']}'.isNotEmpty;
                    return Masquable(
                        'fs_messages:${m['id']}',
                        Column(key: ValueKey('dm${m['id']}'), children: [
                          if (nouveauJour)
                            Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(color: _card.withOpacity(0.8), borderRadius: BorderRadius.circular(12)),
                                    child: Text(_jour(m['created_at']), style: _g.copyWith(fontSize: 11, fontWeight: FontWeight.w700)))),
                          TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 420),
                              curve: Curves.easeOutBack,
                              builder: (_, v, child) => Opacity(
                                  opacity: v.clamp(0.0, 1.0),
                                  child: Transform.translate(
                                      offset: Offset(moi ? (1 - v) * 40 : -(1 - v) * 40, (1 - v) * 14),
                                      child: Transform.scale(scale: 0.8 + 0.2 * v, alignment: moi ? Alignment.bottomRight : Alignment.bottomLeft, child: child))),
                              child: _Glisse(
                                  onReply: () => _repondre(m, moi),
                                  child: Align(
                                    alignment: moi ? Alignment.centerRight : Alignment.centerLeft,
                                    child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onDoubleTap: () {
                                          HapticFeedback.lightImpact();
                                          _reagir(m, '❤️');
                                        },
                                        onLongPress: () {
                                          HapticFeedback.mediumImpact();
                                          _menuMessage(context, m, moi);
                                        },
                                        child: Container(
                                          constraints: BoxConstraints(maxWidth: large),
                                          margin: EdgeInsets.only(top: memeAvant ? 2 : 8, bottom: 1),
                                          padding: gros && !cite ? const EdgeInsets.symmetric(horizontal: 4) : const EdgeInsets.fromLTRB(14, 9, 14, 6),
                                          decoration: gros && !cite
                                              ? null
                                              : BoxDecoration(
                                                  gradient: moi ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7B2FFF), Color(0xFFF0309A)]) : null,
                                                  color: moi ? null : _card,
                                                  border: moi ? null : Border.all(color: _violet.withOpacity(0.18)),
                                                  borderRadius: BorderRadius.only(
                                                      topLeft: const Radius.circular(22),
                                                      topRight: const Radius.circular(22),
                                                      bottomLeft: Radius.circular(moi || memeApres ? 22 : 5),
                                                      bottomRight: Radius.circular(!moi || memeApres ? 22 : 5)),
                                                  boxShadow: [BoxShadow(color: (moi ? const Color(0xFF7B2FFF) : Colors.black).withOpacity(0.28), blurRadius: 14, offset: const Offset(0, 5))]),
                                          child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                                            if (cite) _citation(m, moi),
                                            Align(
                                                alignment: Alignment.centerLeft,
                                                widthFactor: 1,
                                                child: Text(texte,
                                                    style: gros
                                                        ? const TextStyle(fontSize: 44, height: 1.2)
                                                        : moi
                                                            ? const TextStyle(color: Colors.white, fontSize: 15.5, height: 1.35)
                                                            : _b.copyWith(fontSize: 15.5, height: 1.35))),
                                            if (!memeApres) ...[
                                              const SizedBox(height: 3),
                                              Row(mainAxisSize: MainAxisSize.min, children: [
                                                Text(_heure(m['created_at']).split(' ').last, style: TextStyle(color: moi ? Colors.white70 : clair.withOpacity(0.55), fontSize: 10)),
                                                if (moi) _coches(m),
                                              ]),
                                            ],
                                          ]),
                                        )),
                                  ))),
                          _reactions(m, moi),
                        ]));
                  },
                );
              },
            ),
          ),
          AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: _rep == null
                  ? const SizedBox(width: double.infinity)
                  : Container(
                      margin: const EdgeInsets.fromLTRB(12, 0, 12, 2),
                      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                      decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(16), border: Border.all(color: _violet.withOpacity(0.35))),
                      child: Row(children: [
                        Icon(Icons.reply_rounded, color: _violet, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Réponse à ${_rep!['nom']}', style: TextStyle(color: _violet, fontSize: 12, fontWeight: FontWeight.w800)),
                          Text('${_rep!['texte']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: _g.copyWith(fontSize: 13)),
                        ])),
                        IconButton(icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => setState(() => _rep = null)),
                      ]))),
          _ComposerDM(_c, _envoyer),
        ])),
      );
}

class _Glisse extends StatefulWidget {
  final Widget child;
  final VoidCallback onReply;
  const _Glisse({required this.child, required this.onReply});
  @override
  State<_Glisse> createState() => _GlisseState();
}

class _GlisseState extends State<_Glisse> {
  double dx = 0;
  bool declenche = false;

  void _fin() => setState(() {
        dx = 0;
        declenche = false;
      });

  @override
  Widget build(BuildContext context) => GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (d) {
        setState(() => dx = (dx + d.delta.dx).clamp(0.0, 70.0).toDouble());
        if (dx >= 56 && !declenche) {
          declenche = true;
          HapticFeedback.mediumImpact();
          widget.onReply();
        }
      },
      onHorizontalDragEnd: (_) => _fin(),
      onHorizontalDragCancel: _fin,
      child: Stack(alignment: Alignment.centerLeft, children: [
        Positioned(left: 6, child: Opacity(opacity: (dx / 56).clamp(0.0, 1.0), child: Icon(Icons.reply_rounded, color: _violet))),
        AnimatedContainer(duration: Duration(milliseconds: dx == 0 ? 200 : 0), curve: Curves.easeOutCubic, transform: Matrix4.translationValues(dx, 0, 0), child: widget.child),
      ]));
}

class _Points extends StatefulWidget {
  const _Points();
  @override
  State<_Points> createState() => _PointsState();
}

class _PointsState extends State<_Points> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: c,
      builder: (_, __) => Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < 3; i++)
              Builder(builder: (_) {
                final v = sin(c.value * 2 * pi - i * 0.9);
                return Transform.translate(
                    offset: Offset(0, -3 * v),
                    child: Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        decoration: BoxDecoration(shape: BoxShape.circle, color: _violet.withOpacity(0.45 + 0.4 * (v + 1) / 2))));
              }),
          ]));
}

class _ComposerDM extends StatefulWidget {
  final TextEditingController c;
  final VoidCallback envoyer;
  const _ComposerDM(this.c, this.envoyer);
  @override
  State<_ComposerDM> createState() => _ComposerDMState();
}

class _ComposerDMState extends State<_ComposerDM> {
  bool plein = false;
  @override
  void initState() {
    super.initState();
    plein = widget.c.text.trim().isNotEmpty;
    widget.c.addListener(_maj);
  }

  @override
  void dispose() {
    widget.c.removeListener(_maj);
    super.dispose();
  }

  void _maj() {
    final p = widget.c.text.trim().isNotEmpty;
    if (p != plein && mounted) setState(() => plein = p);
  }

  Widget _rapides() => AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: plein
          ? const SizedBox(width: double.infinity)
          : SizedBox(
              height: 46,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.only(bottom: 6), children: [
                for (final e in ['❤️', '😂', '👍', '🔥', '🙏', '😍', '🎉', '😮'])
                  Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Presse(
                          onTap: () {
                            widget.c.text = e;
                            widget.envoyer();
                          },
                          child: Container(
                              width: 42,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: _card, shape: BoxShape.circle, border: Border.all(color: _violet.withOpacity(0.25))),
                              child: Text(e, style: const TextStyle(fontSize: 21))))),
              ])));

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _rapides(),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: _violet.withOpacity(0.35)),
                  boxShadow: [BoxShadow(color: _violet.withOpacity(0.18), blurRadius: 14)],
                ),
                child: TextField(
                  controller: widget.c,
                  minLines: 1,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(color: clair),
                  decoration: InputDecoration(
                    hintText: 'Écris un message…',
                    hintStyle: TextStyle(color: clair.withOpacity(0.5)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedScale(
              scale: plein ? 1 : 0.85,
              duration: const Duration(milliseconds: 180),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: plein ? [_violet, const Color(0xFFEC4899)] : [_card, _card]),
                  boxShadow: plein ? [BoxShadow(color: _violet.withOpacity(0.5), blurRadius: 16)] : [],
                ),
                child: IconButton(
                  icon: Icon(Icons.send_rounded, size: 22, color: plein ? Colors.white : clair.withOpacity(0.4)),
                  onPressed: plein ? widget.envoyer : null,
                ),
              ),
            ),
          ]),
          ]),
        ),
      );
}

bool _memeJour(dynamic a, dynamic b) {
  final x = DateTime.tryParse('$a')?.toLocal(), y = DateTime.tryParse('$b')?.toLocal();
  return x != null && y != null && x.year == y.year && x.month == y.month && x.day == y.day;
}

String _jour(dynamic iso) {
  final d = DateTime.tryParse('$iso')?.toLocal();
  if (d == null) return '';
  final n = DateTime.now();
  final j = DateTime(d.year, d.month, d.day);
  final delta = DateTime(n.year, n.month, n.day).difference(j).inDays;
  if (delta == 0) return 'Aujourd’hui';
  if (delta == 1) return 'Hier';
  String z(int v) => v.toString().padLeft(2, '0');
  return '${z(d.day)}/${z(d.month)}/${d.year}';
}

/// Message fait seulement d'émojis (jusqu'à 6) : affiché en grand, sans bulle.
bool _soloEmoji(String s) {
  final r = s.runes.toList();
  if (r.isEmpty || r.length > 12) return false;
  return r.every((c) => c > 0x2000 || c == 0x20) && r.where((c) => c > 0x1F000).length <= 6;
}
