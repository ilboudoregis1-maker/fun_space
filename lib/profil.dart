import 'package:flutter/material.dart';
import 'commun.dart';
import 'compte.dart';
import 'commu.dart';
import 'apropos.dart';
import 'journal.dart';
import 'questions.dart';
import 'etat.dart';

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

  Widget chiffre(IconData ic, Color c, String n, String nom) => Expanded(
      child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: verre(c),
          child: Column(children: [
            Icon(ic, color: c, size: 22),
            const SizedBox(height: 4),
            Text(n, style: st(19, clair)),
            Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: doux, fontSize: 11)),
          ])));

  Widget ligne(IconData ic, Color c, String nom, VoidCallback f, {Widget? fin}) => ListTile(
      onTap: f,
      leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: c.withOpacity(0.18), borderRadius: BorderRadius.circular(13)), child: Icon(ic, color: c, size: 22)),
      title: Text(nom, style: st(14, clair)),
      trailing: fin ?? Icon(Icons.chevron_right_rounded, color: doux));

  List<Widget> groupe(String nom, List<Widget> lignes) => [
        Padding(padding: const EdgeInsets.fromLTRB(6, 20, 6, 8), child: Text(nom.toUpperCase(), style: st(12, doux).copyWith(letterSpacing: 2))),
        Material(color: surface, borderRadius: BorderRadius.circular(22), clipBehavior: Clip.antiAlias, child: Column(children: lignes)),
      ];

  @override
  Widget build(BuildContext context) {
    final miens = posts.value.where((p) => p.auteur.toLowerCase() == pseudo.value.toLowerCase()).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 28), children: [
      Stack(alignment: Alignment.topCenter, children: [
        Container(height: 110, width: double.infinity, decoration: neon(violet)),
        Padding(
            padding: const EdgeInsets.only(top: 56),
            child: Column(children: [
              Presse(
                  onTap: choisirPhoto,
                  child: Stack(alignment: Alignment.bottomRight, children: [
                    Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(shape: BoxShape.circle, color: fond), child: avatar(pseudo.value, 52)),
                    const CircleAvatar(radius: 17, backgroundColor: cyan, child: Icon(Icons.photo_camera_rounded, size: 18, color: nuit)),
                  ])),
              const SizedBox(height: 8),
              Text(pseudo.value, style: st(24, clair)),
              const SizedBox(height: 6),
              Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [bleu, violet]), borderRadius: BorderRadius.circular(20)),
                  child: Text('${t('Niveau', 'Level')} $niveau', style: st(12))),
            ])),
      ]),
      const SizedBox(height: 14),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: (points.value % 100) / 100, minHeight: 8, color: accent, backgroundColor: surface)),
      const SizedBox(height: 4),
      Text('${100 - points.value % 100} ${t('points avant le niveau suivant', 'points to the next level')}', textAlign: TextAlign.center, style: TextStyle(color: doux, fontSize: 12)),
      const SizedBox(height: 14),
      Row(children: [
        chiffre(Icons.star_rounded, ambre, '${points.value}', 'Points'),
        chiffre(Icons.article_rounded, bleu, '${miens.length}', t('Publications', 'Posts')),
        chiffre(Icons.favorite_rounded, rose, '${miens.fold(0, (n, p) => n + p.likes)}', t('J’aime', 'Likes')),
      ]),
      ...groupe(t('Mon espace', 'My space'), [
        ligne(Icons.article_rounded, bleu, t('Mes publications', 'My posts'), () => ouvrir(context, () => t('Mes publications', 'My posts'), (c) => fil(c, posts.value.where((p) => p.auteur.toLowerCase() == pseudo.value.toLowerCase())))),
        ligne(Icons.favorite_rounded, rose, t('Mes j’aime', 'My likes'), () => ouvrir(context, () => t('Mes j’aime', 'My likes'), (c) => fil(c, posts.value.where((p) => p.aime)))),
        ligne(Icons.forum_rounded, cyan, t('Mes questions et réponses', 'My questions and replies'), () => aller(context, const PageQuestions())),
        ligne(Icons.menu_book_rounded, violet, t('Mon journal intime', 'My private diary'), () => aller(context, const PageJournal())),
      ]),
      ...groupe(t('Préférences', 'Preferences'), [
        ligne(sombre.value ? Icons.dark_mode_rounded : Icons.light_mode_rounded, violet, t('Thème sombre', 'Dark theme'), changerTheme, fin: Switch(value: sombre.value, onChanged: (_) => changerTheme())),
        ligne(Icons.language_rounded, vert, t('Langue', 'Language'), changerLangue, fin: Text(t('Français', 'English'), style: st(13, accent))),
      ]),
      ...groupe(t('Application', 'App'), [
        ligne(Icons.system_update_rounded, vert, t('Rechercher une mise à jour', 'Check for updates'), verifierMaj, fin: Text('v$versionInstallee', style: st(13, doux))),
        ligne(Icons.verified_rounded, violet, t('Créée par ILBOUDO Régis Canisius', 'Created by ILBOUDO Régis Canisius'), () => aller(context, const PageAPropos())),
        ligne(Icons.info_rounded, bleu, t('À propos', 'About'), () => aller(context, const PageAPropos())),
      ]),
      ...groupe(t('Compte', 'Account'), [
        ligne(Icons.logout_rounded, ambre, t('Se déconnecter', 'Log out'), deconnecter),
        ligne(Icons.delete_forever_rounded, rose, t('Supprimer mon compte', 'Delete my account'), () => aller(context, const PageSuppression())),
      ]),
    ]);
  }
}
