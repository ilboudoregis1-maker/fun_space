import 'package:flutter/material.dart';
import 'commun.dart';

void ouvrir(BuildContext context, String Function() nom, List<Widget> Function() corps) => Navigator.push(
    context,
    MaterialPageRoute(
        builder: (_) => AnimatedBuilder(
            animation: Listenable.merge([langue, posts]),
            builder: (_, __) => Scaffold(appBar: AppBar(title: Text(nom())), body: ListView(padding: const EdgeInsets.all(16), children: corps())))));

List<Widget> fil(Iterable<Post> p) => p.isEmpty
    ? [Center(child: Text(t('Rien pour le moment', 'Nothing yet')))]
    : [for (final x in p) boite(Text('${x.auteur} : ${x.texte}\n❤️ ${x.likes}   💬 ${x.com.length}'))];

class PageProfil extends StatelessWidget {
  const PageProfil({super.key});
  @override
  Widget build(BuildContext context) {
    final miens = posts.value.where((p) => p.auteur == pseudo.value);
    Widget ligne(String nom, List<Widget> Function() corps) => Presse(
        onTap: () => ouvrir(context, () => nom, corps),
        child: boite(Text('$nom   ›', style: st(15, nuit))));
    return ListView(padding: const EdgeInsets.all(16), children: [
      entete(),
      const Center(child: CircleAvatar(radius: 52, backgroundColor: bleu, child: Text('😎', style: TextStyle(fontSize: 54)))),
      Center(child: Text(pseudo.value, style: st(22, nuit))),
      Center(child: Text('${miens.length} ${t('publications', 'posts')} • ${miens.fold(0, (n, p) => n + p.likes)} ❤️', style: st(14, bleu))),
      const SizedBox(height: 12),
      FilledButton(onPressed: () => saisir(context, t('Ton pseudo', 'Your name'), (s) => pseudo.value = s), child: Text(t('Modifier mon profil', 'Edit profile'))),
      const SizedBox(height: 12),
      ligne(t('📋 Mes activités', '📋 My activity'), () => fil(posts.value.where((p) => p.auteur == pseudo.value))),
      ligne(t('⭐ Mes j’aime', '⭐ My likes'), () => fil(posts.value.where((p) => p.aime))),
      Presse(onTap: () => langue.value = langue.value == 'fr' ? 'en' : 'fr', child: boite(Text(t('🌍 Langue : français', '🌍 Language: English'), style: st(15, nuit)))),
      ligne(t('🔒 Confidentialité', '🔒 Privacy'), () => [Text(t('Ton pseudo, tes publications et commentaires sont visibles par tous.', 'Your name, posts and comments are visible to everyone.'))]),
      ligne(t('ℹ️ À propos', 'ℹ️ About'), () => [Text(t('FUN-SPACE : joue, échange, partage. Tout gage peut être passé.', 'FUN-SPACE: play, chat, share. Any dare can be skipped.'))]),
    ]);
  }
}
