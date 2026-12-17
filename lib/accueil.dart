import 'package:flutter/material.dart';
import 'commun.dart';
import 'journal.dart';
import 'prefere.dart';
import 'questions.dart';
import 'apropos.dart';
import 'salle.dart';
import 'commu.dart';

class PageAccueil extends StatelessWidget {
  final ValueChanged<int> versOnglet;
  const PageAccueil(this.versOnglet, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 20), children: [
      entete(),
      Apparait(Container(
          padding: const EdgeInsets.all(20),
          decoration: neon(bleu),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Salut', 'Hi'), style: st(14, cyan)),
                Text(pseudo.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(24)),
                Text(t('Joue • Échange • Partage', 'Play • Chat • Share'), style: st(13)),
              ])),
              const Flotte(Icon(Icons.rocket_launch_rounded, color: cyan, size: 70)),
            ]),
            const SizedBox(height: 14),
            Text('${t('Niveau', 'Level')} $niveau  •  ${points.value} pts', style: st(13)),
            const SizedBox(height: 6),
            ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: (points.value % 100) / 100, minHeight: 8, color: cyan, backgroundColor: Colors.white24)),
          ]))),
      const SizedBox(height: 14),
      Apparait(delai: 100, Presse(
          onTap: () => aller(context, const PageJournal()),
          child: Container(
              padding: const EdgeInsets.all(16),
              decoration: verre(dore),
              child: Row(children: [
                Icon(Icons.menu_book_rounded, color: dore, size: 38),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('MON JOURNAL INTIME', 'MY PRIVATE DIARY'), style: st(11, dore)),
                  Text(t('Comment s’est passée ta journée ?', 'How was your day?'), style: st(16, clair)),
                ])),
                Icon(Icons.chevron_right_rounded, color: doux),
              ])))),
      const SizedBox(height: 12),
      Presse(
          onTap: () => aller(context, const PageSalle()),
          child: Container(
              padding: const EdgeInsets.all(18),
              decoration: neon(violet),
              child: Row(children: [
                const Icon(Icons.sports_esports_rounded, color: Colors.white, size: 40),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('Jouer à plusieurs', 'Play together'), style: st(18)),
                  Text(t('En local ou en ligne, tour à tour', 'Local or online, turn by turn'), style: const TextStyle(color: Colors.white70)),
                ])),
                const Icon(Icons.chevron_right_rounded, color: Colors.white),
              ]))),
      titre(t('Explorer', 'Explore')),
      GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: [
            tuile(vert, Icons.casino_rounded, t('La roue', 'The wheel'), t('Personnalisable', 'Customisable'), () => versOnglet(1)),
            tuile(bleu, Icons.forum_rounded, t('Questions', 'Questions'), t('Réponses anonymes', 'Anonymous replies'), () => aller(context, const PageQuestions())),
            tuile(rose, Icons.menu_book_rounded, t('Mon journal', 'My diary'), t('Secret, rien qu’à toi', 'Just for you'), () => aller(context, const PageJournal())),
            tuile(const Color(0xFFFF8A1F), Icons.compare_arrows_rounded, t('Tu préfères ?', 'Would you rather?'), t('Choisis ton camp', 'Pick a side'), () => aller(context, const PagePrefere())),
            tuile(const Color(0xFF0E9FB5), Icons.groups_rounded, t('Communauté', 'Community'), t('Partage et réagis', 'Share and react'), () => versOnglet(3)),
            tuile(const Color(0xFF5B5BD6), Icons.info_rounded, t('À propos', 'About'), 'FUN-SPACE', () => aller(context, const PageAPropos())),
          ]),
      titre(t('Activité récente', 'Recent activity')),
      if (posts.value.isEmpty)
        boite(Text(t('Aucune publication pour le moment. Lance la première avec le bouton +', 'No post yet. Start with the + button'), style: TextStyle(color: doux))),
      for (final p in posts.value.take(3)) cartePost(context, p),
    ]);
  }

  Widget tuile(Color c, IconData icone, String nom, String sous, VoidCallback f) => Presse(
      onTap: f,
      child: Container(
          padding: const EdgeInsets.all(12),
          decoration: neon(c),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Align(alignment: Alignment.topRight, child: LayoutBuilder(builder: (_, b) => Icon(icone, color: Colors.white, size: b.maxHeight.clamp(20.0, 52.0).toDouble())))),
            Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(16)),
            Text(sous, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ])));
}
