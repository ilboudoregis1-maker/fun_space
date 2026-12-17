import 'package:flutter/material.dart';
import 'commun.dart';
import 'compte.dart';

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

Widget cartePost(BuildContext context, Post p) {
  var corps = sansSymbole(p.texte);
  String? genre;
  for (final g in ['Roue', 'Défi réussi', 'Quiz']) {
    if (corps.startsWith('$g · ') || corps.startsWith('$g : ')) {
      genre = g;
      corps = corps.substring(g.length + 3);
    }
  }
  Widget action(IconData ic, String n, Color c, VoidCallback f) => Presse(
      onTap: f,
      child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: c.withOpacity(0.14), borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(ic, size: 18, color: c),
            const SizedBox(width: 6),
            Text(n, style: st(13, clair)),
          ])));
  return boite(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      avatar(p.auteur, 21),
      const SizedBox(width: 12),
      Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.auteur, style: st(15, clair)),
        Text(ilYa(p.date), style: TextStyle(color: doux, fontSize: 12)),
      ])),
      if (genre != null)
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(border: Border.all(color: accent), borderRadius: BorderRadius.circular(12)),
            child: Text(genre.toUpperCase(), style: st(10, accent))),
    ]),
    Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(corps, style: TextStyle(color: clair, fontSize: 16, height: 1.4))),
    Row(children: [
      action(p.aime ? Icons.favorite_rounded : Icons.favorite_border_rounded, '${p.likes}', rose, () => aimer(p)),
      const SizedBox(width: 10),
      action(Icons.chat_bubble_outline_rounded, '${p.com.length}', accent, () => commentaires(context, p.id)),
    ]),
  ]), doux);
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
    if (onglet == 2) liste.retainWhere((p) => p.auteur == pseudo.value);
    final noms = [t('Récents', 'Latest'), t('Top', 'Top'), t('Les miens', 'Mine')];
    final membres = posts.value.map((p) => p.auteur).toSet();
    return RefreshIndicator(
        onRefresh: recharger,
        child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(16), children: [
          entete(),
          Text(t('Communauté', 'Community'), style: st(28, clair)),
          Text('${posts.value.length} ${t('publications récentes', 'recent posts')}  ·  ${membres.length} ${t('membres actifs', 'active members')}', style: TextStyle(color: doux)),
          const SizedBox(height: 14),
          if (membres.isNotEmpty)
            SizedBox(
                height: 74,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final m in membres.take(15))
                    Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Column(children: [
                          Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [cyan, violet, rose])), child: avatar(m, 24)),
                          SizedBox(width: 58, child: Text(m, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(color: doux, fontSize: 11))),
                        ])),
                ])),
          const SizedBox(height: 8),
          Presse(
              onTap: () => saisir(context, t('Nouvelle publication', 'New post'), publier),
              child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: verre(),
                  child: Row(children: [
                    avatar(pseudo.value, 20),
                    const SizedBox(width: 12),
                    Expanded(child: Text(t('Quoi de neuf ?', 'What’s new?'), style: TextStyle(color: doux, fontSize: 15))),
                    Icon(Icons.send_rounded, color: accent),
                  ]))),
          const SizedBox(height: 14),
          Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                for (var k = 0; k < 3; k++)
                  Expanded(
                      child: Presse(
                          onTap: () => setState(() => onglet = k),
                          child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: onglet == k ? bleu : Colors.transparent, borderRadius: BorderRadius.circular(16)),
                              child: Text(noms[k], style: st(13, onglet == k ? Colors.white : doux))))),
              ])),
          const SizedBox(height: 14),
          for (final p in liste) cartePost(context, p),
          if (liste.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Text(t('Aucune publication ici. Lance la première.', 'Nothing here yet. Post first.'), textAlign: TextAlign.center, style: TextStyle(color: doux))),
        ]));
  }
}
