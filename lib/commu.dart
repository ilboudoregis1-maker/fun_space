import 'social_maquette.dart';
import 'an_deco.dart';
import 'masques.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'commun.dart';
import 'compte.dart';
import 'wow.dart';

String sansSymbole(String s) => s.replaceFirst(RegExp(r'^[^A-Za-zÀ-ÿ0-9]+'), '');

String ilYa(DateTime? d) {
  if (d == null) return '';
  final x = DateTime.now().difference(d);
  if (x.inMinutes < 1) return t('à l’instant', 'just now');
  if (x.inHours < 1) return '${x.inMinutes} min';
  if (x.inDays < 1) return '${x.inHours} h';
  return '${x.inDays} ${t('j', 'd')}';
}

void commentaires(BuildContext context, int id) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (d) => AnimatedBuilder(
        animation: posts,
        builder: (_, __) {
          final trouves = posts.value.where((x) => x.id == id).toList();
          final p = trouves.isEmpty ? null : trouves.first;
          if (p == null) return const SizedBox(height: 100);
          return SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: Column(children: [
                Padding(padding: const EdgeInsets.all(16), child: Text('${t('Commentaires', 'Comments')} (${p.com.length})', style: st(17, clair))),
                Expanded(
                    child: ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
                  for (final c in p.com)
                    Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: verre(),
                        child: Text(c, style: TextStyle(color: clair))),
                  if (p.com.isEmpty) Center(child: Text(t('Sois le premier à commenter', 'Be the first to comment'), style: TextStyle(color: doux))),
                ])),
                Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton.icon(
                        onPressed: () => saisir(context, t('Commenter', 'Comment'), (s) => commenter(p, s)),
                        icon: const Icon(Icons.edit_rounded),
                        label: Text(t('Écrire un commentaire', 'Write a comment')))),
              ]));
        }));

Future<void> supprimerPost(Post p) => essayer(() async {
      final r = await base.from('posts').delete().eq('id', p.id).select();
      if (r.isEmpty) {
        message(t('Suppression refusée (lance funspace-maj2.sql)', 'Deletion refused'));
        return;
      }
      posts.value = posts.value.where((x) => x.id != p.id).toList();
      message(t('Publication supprimée', 'Post deleted'));
    });

void _confirmerSuppression(BuildContext context, Post p) => showDialog(
    context: context,
    builder: (d) => AlertDialog(title: Text(t('Supprimer cette publication ?', 'Delete this post?')), content: Text(t('Ses commentaires seront aussi supprimés.', 'Its comments will be deleted too.')), actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(t('Annuler', 'Cancel'))),
          FilledButton(
              onPressed: () {
                Navigator.pop(d);
                supprimerPost(p);
              },
              child: Text(t('Supprimer', 'Delete'))),
        ]));

Widget cartePost(BuildContext context, Post p) => Masquable('posts:${p.id}', _carte(context, p));

Widget _carte(BuildContext context, Post p) {
  var corps = sansSymbole(p.texte);
  String? genre;
  for (final g in ['Roue', 'Défi réussi', 'Quiz']) {
    if (corps.startsWith('$g · ') || corps.startsWith('$g : ')) {
      genre = g;
      corps = corps.substring(g.length + 3);
    }
  }
  final mien = p.auteur.toLowerCase() == pseudo.value.toLowerCase();
  Widget action(IconData ic, String n, Color c, VoidCallback f) => Expanded(
      child: Presse(
          onTap: f,
          child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(ic, size: 20, color: c),
                const SizedBox(width: 6),
                Text(n, style: st(13, doux)),
              ]))));
  return boite(
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          avatar(p.auteur, 21),
          const SizedBox(width: 12),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.auteur, style: st(15, clair)),
            Text(genre == null ? ilYa(p.date) : '${ilYa(p.date)}  ·  $genre', style: TextStyle(color: doux, fontSize: 12)),
          ])),
          PopupMenuButton<String>(
              icon: Icon(Icons.more_horiz_rounded, color: doux),
              onSelected: (v) {
                if (v == 'supprimer') {
                  _confirmerSuppression(context, p);
                } else {
                  Clipboard.setData(ClipboardData(text: corps));
                  message(t('Texte copié', 'Text copied'));
                }
              },
              itemBuilder: (_) => [
                    PopupMenuItem(value: 'copier', child: Text(t('Copier le texte', 'Copy text'))),
                    if (mien) PopupMenuItem(value: 'supprimer', child: Text(t('Supprimer', 'Delete'), style: const TextStyle(color: rose))),
                  ]),
        ]),
        GestureDetector(behavior: HitTestBehavior.opaque, onLongPress: () => mien ? _confirmerSuppression(context, p) : masquer(context, 'posts:${p.id}'), child: Padding(padding: const EdgeInsets.fromLTRB(0, 12, 0, 12), child: Text(corps, style: TextStyle(color: clair, fontSize: 16, height: 1.45)))),
        Divider(height: 1, color: doux.withOpacity(0.2)),
        Row(children: [
          action(p.aime ? Icons.favorite_rounded : Icons.favorite_border_rounded, '${p.likes}', p.aime ? rose : doux, () => aimer(p)),
          action(Icons.chat_bubble_outline_rounded, '${p.com.length}', doux, () => commentaires(context, p.id)),
          action(Icons.ios_share_rounded, t('Partager', 'Share'), doux, () => essayer(() async {
                await SharePlus.instance.share(ShareParams(text: '${p.auteur} : $corps\n\nFUN-SPACE'));
              })),
        ]),
      ]),
      doux);
}

class PageCommu extends StatefulWidget {
  const PageCommu({super.key});
  @override
  State<PageCommu> createState() => _C();
}

class _C extends State<PageCommu> {
  int onglet = 0;

  @override
  Widget build(BuildContext context) {
    final liste = [...posts.value];
    if (onglet == 1) liste.sort((x, y) => y.likes - x.likes);
    if (onglet == 2) liste.retainWhere((p) => p.auteur.toLowerCase() == pseudo.value.toLowerCase());
    final noms = [t('Récents', 'Latest'), t('Top', 'Top'), t('Les miens', 'Mine')];
    final membres = posts.value.map((p) => p.auteur).toSet();
    return RefreshIndicator(
        onRefresh: () async {
          majWow.value++;
          await recharger();
        },
        child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
          const PageWow(resume: true),
          Container(
              padding: const EdgeInsets.all(14),
              decoration: verre(violet),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Presse(
                    onTap: () => saisir(context, t('Nouvelle publication', 'New post'), publier),
                    child: Row(children: [
                      avatar(pseudo.value, 20),
                      const SizedBox(width: 12),
                      Expanded(child: Text(t('Quoi de neuf ?', 'What’s new?'), style: st(16, doux))),
                      const CircleAvatar(radius: 20, backgroundColor: violet, child: Icon(Icons.send_rounded, color: Colors.white, size: 18)),
                    ])),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final (nom, debut) in [
                    (t('🎉 Vœu 2027', '🎉 2027 wish'), t('Mon vœu pour 2027 : ', 'My wish for 2027: ')),
                    (t('🙏 Merci', '🙏 Thanks'), t('Merci à ', 'Thanks to ')),
                    (t('😄 Humeur', '😄 Mood'), t('Aujourd’hui je me sens ', 'Today I feel ')),
                  ])
                    ActionChip(label: Text(nom), onPressed: () => saisir(context, nom, publier, debut)),
                ]),
                const SizedBox(height: 4),
                Text('${posts.value.length} ${t('publications', 'posts')}  ·  ${membres.length} ${t('membres actifs', 'active members')}', style: TextStyle(color: doux, fontSize: 12)),
              ])),
          if (membres.isNotEmpty) ...[
            const SizedBox(height: 16),
            SizedBox(
                height: 76,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final m in membres.take(15))
                    Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Column(children: [
                          Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [cyan, violet, rose])), child: avatar(m, 24)),
                          SizedBox(width: 58, child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(color: doux, fontSize: 11))),
                        ])),
                ])),
          ],
          const SizedBox(height: 12),
          SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [for (var k = 0; k < 3; k++) ButtonSegment(value: k, label: Text(noms[k]))],
              selected: {onglet},
              onSelectionChanged: (s) => setState(() => onglet = s.first)),
          const SizedBox(height: 14),
          for (final p in liste) cartePost(context, p),
          if (liste.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Text(t('Aucune publication ici. Lance la première.', 'Nothing here yet. Post first.'), textAlign: TextAlign.center, style: TextStyle(color: doux))),
        ]));
  }
}
