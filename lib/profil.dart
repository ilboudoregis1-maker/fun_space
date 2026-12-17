import 'package:flutter/material.dart';
import 'commun.dart';
import 'compte.dart';

void ouvrir(BuildContext context, String Function() nom, List<Widget> Function() corps) => Navigator.push(
    context,
    MaterialPageRoute(
        builder: (_) => AnimatedBuilder(
            animation: Listenable.merge([langue, posts, sombre]),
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
        child: boite(Text('$nom   ›', style: st(15, clair))));
    return ListView(padding: const EdgeInsets.all(16), children: [
      entete(),
      Center(
          child: Presse(
              onTap: choisirPhoto,
              child: Stack(alignment: Alignment.bottomRight, children: [
                avatar(pseudo.value, 56),
                const CircleAvatar(radius: 17, backgroundColor: cyan, child: Icon(Icons.photo_camera_rounded, size: 18, color: nuit)),
              ]))),
      const SizedBox(height: 8),
      Center(child: Text(pseudo.value, style: st(22, clair))),
      Center(child: Text('${miens.length} ${t('publications', 'posts')} • ${miens.fold(0, (n, p) => n + p.likes)} ❤️', style: st(14, accent))),
      Center(child: Text('${t('Niveau', 'Level')} $niveau • ${points.value} pts', style: st(14, dore))),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: choisirPhoto, icon: const Icon(Icons.add_a_photo_rounded), label: Text(t('Changer ma photo', 'Change my photo'))),
      const SizedBox(height: 12),
      ligne(t('📋 Mes activités', '📋 My activity'), () => fil(posts.value.where((p) => p.auteur == pseudo.value))),
      ligne(t('⭐ Mes j’aime', '⭐ My likes'), () => fil(posts.value.where((p) => p.aime))),
      Presse(onTap: changerTheme, child: boite(Text(sombre.value ? t('🌙 Thème : sombre', '🌙 Theme: dark') : t('☀️ Thème : clair', '☀️ Theme: light'), style: st(15, clair)))),
      Presse(onTap: changerLangue, child: boite(Text(t('🌍 Langue : français', '🌍 Language: English'), style: st(15, clair)))),
      ligne(t('🔒 Confidentialité', '🔒 Privacy'), () => [Text(t('Ton pseudo, ta photo, tes publications et commentaires sont visibles par tous.', 'Your name, photo, posts and comments are visible to everyone.'))]),
      Presse(onTap: deconnecter, child: boite(Text(t('🚪 Se déconnecter', '🚪 Log out'), style: st(15, rose)))),
      ligne(t('ℹ️ À propos', 'ℹ️ About'), () => [Text(t('FUN-SPACE : joue, échange, partage. Tout gage peut être passé.', 'FUN-SPACE: play, chat, share. Any dare can be skipped.'))]),
    ]);
  }
}
