import 'package:flutter/material.dart';
import 'commun.dart';

class PageCommu extends StatefulWidget {
  const PageCommu({super.key});
  @override
  State<PageCommu> createState() => _C();
}

class _C extends State<PageCommu> {
  int onglet = 0;
  int? vote;
  Widget choix(int k, String nom, int voix) {
    final total = 12 + (vote == null ? 0 : 1), n = voix + (vote == k ? 1 : 0);
    return GestureDetector(
        onTap: () => setState(() => vote ??= k),
        child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(children: [
              Text('$nom   ${(n * 100 / total).round()}%', style: st(14, nuit)),
              LinearProgressIndicator(value: n / total, minHeight: 12),
            ])));
  }

  @override
  Widget build(BuildContext context) {
    final liste = [...posts.value];
    if (onglet == 1) liste.sort((x, y) => y.likes - x.likes);
    final noms = [t('Tous', 'All'), t('Populaires', 'Popular'), t('Sondages', 'Polls')];
    return ListView(padding: const EdgeInsets.all(16), children: [
      entete(),
      Wrap(spacing: 8, children: [
        for (var k = 0; k < 3; k++) ChoiceChip(label: Text(noms[k]), selected: onglet == k, onSelected: (_) => setState(() => onglet = k))
      ]),
      const SizedBox(height: 12),
      if (onglet != 1) boite(Column(children: [Text('Été ou hiver ? ❄️☀️', style: st(17, nuit)), choix(0, 'Été ☀️', 7), choix(1, 'Hiver ❄️', 5)])),
      if (onglet != 2) for (final p in liste) carte(p),
    ]);
  }

  Widget carte(Post p) => boite(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('👤 ${p.auteur}', style: st(14, bleu)),
        Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(p.texte, style: st(15, nuit))),
        for (final c in p.com) Text('↳ $c'),
        Row(children: [
          TextButton.icon(
              onPressed: () => setState(() {
                    p.aime = !p.aime;
                    p.likes += p.aime ? 1 : -1;
                  }),
              icon: Icon(p.aime ? Icons.favorite : Icons.favorite_border, color: Colors.red),
              label: Text('${p.likes}')),
          TextButton.icon(
              onPressed: () => saisir(context, t('Commenter', 'Comment'), (s) => setState(() => p.com.add(s))),
              icon: const Icon(Icons.chat_bubble_outline),
              label: Text('${p.com.length}')),
        ]),
      ]));
}
