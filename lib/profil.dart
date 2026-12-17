import 'package:flutter/material.dart';
import 'commun.dart';
import 'compte.dart';
import 'commu.dart';

void ouvrir(BuildContext context, String Function() nom, List<Widget> Function(BuildContext) corps) => Navigator.push(
    context,
    MaterialPageRoute(
        builder: (_) => AnimatedBuilder(
            animation: Listenable.merge([langue, posts, sombre]),
            builder: (c, __) => Scaffold(appBar: AppBar(title: Text(nom())), body: ListView(padding: const EdgeInsets.all(16), children: corps(c))))));

List<Widget> fil(BuildContext c, Iterable<Post> p) => p.isEmpty
    ? [Center(child: Text(t('Rien pour le moment', 'Nothing yet'), style: TextStyle(color: doux)))]
    : [for (final x in p) cartePost(c, x)];

class PageProfil extends StatelessWidget {
  const PageProfil({super.key});
  @override
  Widget build(BuildContext context) {
    final miens = posts.value.where((p) => p.auteur == pseudo.value);
    Widget chiffre(String n, String nom) => Expanded(
        child: Column(children: [Text(n, style: st(22)), Text(nom, style: const TextStyle(color: Colors.white70, fontSize: 12))]));
    Widget ligne(IconData ic, String nom, VoidCallback f, [Color? c]) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Presse(
            onTap: f,
            child: Container(
                padding: const EdgeInsets.all(14),
                decoration: verre(doux),
                child: Row(children: [
                  Icon(ic, color: c ?? accent),
                  const SizedBox(width: 14),
                  Expanded(child: Text(nom, style: st(15, c ?? clair))),
                  Icon(Icons.chevron_right_rounded, color: doux),
                ]))));
    return ListView(padding: const EdgeInsets.all(16), children: [
      entete(),
      Container(
          padding: const EdgeInsets.all(20),
          decoration: neon(bleu),
          child: Column(children: [
            Presse(
                onTap: choisirPhoto,
                child: Stack(alignment: Alignment.bottomRight, children: [
                  avatar(pseudo.value, 52),
                  const CircleAvatar(radius: 17, backgroundColor: cyan, child: Icon(Icons.photo_camera_rounded, size: 18, color: nuit)),
                ])),
            const SizedBox(height: 10),
            Text(pseudo.value, style: st(22)),
            const SizedBox(height: 14),
            Row(children: [
              chiffre('$niveau', t('Niveau', 'Level')),
              chiffre('${points.value}', 'Points'),
              chiffre('${miens.length}', t('Publications', 'Posts')),
              chiffre('${miens.fold(0, (n, p) => n + p.likes)}', t('J’aime', 'Likes')),
            ]),
          ])),
      titre(t('Mon espace', 'My space')),
      ligne(Icons.article_rounded, t('Mes publications', 'My posts'), () => ouvrir(context, () => t('Mes publications', 'My posts'), (c) => fil(c, posts.value.where((p) => p.auteur == pseudo.value)))),
      ligne(Icons.favorite_rounded, t('Mes j’aime', 'My likes'), () => ouvrir(context, () => t('Mes j’aime', 'My likes'), (c) => fil(c, posts.value.where((p) => p.aime)))),
      titre(t('Réglages', 'Settings')),
      ligne(sombre.value ? Icons.dark_mode_rounded : Icons.light_mode_rounded, sombre.value ? t('Thème sombre', 'Dark theme') : t('Thème clair', 'Light theme'), changerTheme),
      ligne(Icons.language_rounded, t('Langue : français', 'Language: English'), changerLangue),
      ligne(Icons.lock_rounded, t('Confidentialité', 'Privacy'), () => ouvrir(context, () => t('Confidentialité', 'Privacy'), (_) => [Text(t('Ton pseudo, ta photo, tes publications et commentaires sont visibles par tous.', 'Your name, photo, posts and comments are visible to everyone.'), style: TextStyle(color: clair))])),
      ligne(Icons.info_rounded, t('À propos', 'About'), () => ouvrir(context, () => t('À propos', 'About'), (_) => [Text(t('FUN-SPACE : joue, échange, partage. Tout gage peut être passé.', 'FUN-SPACE: play, chat, share. Any dare can be skipped.'), style: TextStyle(color: clair))])),
      ligne(Icons.logout_rounded, t('Se déconnecter', 'Log out'), deconnecter, rose),
    ]);
  }
}
