import 'package:flutter/material.dart';
import 'commun.dart';
import 'compte.dart';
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
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
        entete(),
        Apparait(bienvenue()),
        const SizedBox(height: 12),
        Apparait(delai: 80, jouer(context)),
        section(t('Jeux', 'Games')),
        Row(children: [
          Expanded(child: tuile(vert, Icons.casino_rounded, t('La roue', 'The wheel'), t('Jusqu’à 50 cases', 'Up to 50 slices'), () => versOnglet(1))),
          const SizedBox(width: 12),
          Expanded(child: tuile(const Color(0xFFFF8A1F), Icons.compare_arrows_rounded, t('Tu préfères ?', 'Would you rather?'), t('Choisis ton camp', 'Pick a side'), () => aller(context, const PagePrefere()))),
        ]),
        section(t('Pour toi', 'For you')),
        rang(rose, Icons.forum_rounded, 'Questions', t('Réponses anonymes par lien', 'Anonymous replies by link'), () => aller(context, const PageQuestions())),
        rang(violet, Icons.menu_book_rounded, t('Mon journal intime', 'My private diary'), t('Comment s’est passée ta journée ?', 'How was your day?'), () => aller(context, const PageJournal())),
        section(t('La communauté', 'Community'), t('Tout voir', 'See all'), () => versOnglet(3)),
        if (posts.value.isEmpty)
          boite(Text(t('Aucune publication pour le moment. Lance la première avec le bouton +', 'No post yet. Start with the + button'), style: TextStyle(color: doux))),
        for (final p in posts.value.take(2)) cartePost(context, p),
        rang(const Color(0xFF5B5BD6), Icons.info_rounded, t('À propos', 'About'), 'FUN-SPACE', () => aller(context, const PageAPropos())),
      ]);

  Widget bienvenue() => Container(
      padding: const EdgeInsets.all(20),
      decoration: neon(bleu),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(3), decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white), child: avatar(pseudo.value, 28)),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('Bienvenue', 'Welcome'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
            Text(pseudo.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(22)),
          ])),
          const Flotte(Icon(Icons.rocket_launch_rounded, color: cyan, size: 44)),
        ]),
        const SizedBox(height: 18),
        Row(children: [
          Text('${t('Niveau', 'Level')} $niveau', style: st(13)),
          const Spacer(),
          Text('${points.value} pts', style: st(13, cyan)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: (points.value % 100) / 100, minHeight: 8, color: cyan, backgroundColor: Colors.white24)),
      ]));

  Widget jouer(BuildContext context) => Presse(
      onTap: () => aller(context, const PageSalle()),
      child: Container(
          padding: const EdgeInsets.all(18),
          decoration: neon(violet),
          child: Row(children: [
            const Icon(Icons.groups_rounded, color: Colors.white, size: 38),
            const SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('Jouer à plusieurs', 'Play together'), style: st(18)),
              Text(t('En local ou en ligne', 'Local or online'), style: const TextStyle(color: Colors.white70)),
            ])),
            const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.play_arrow_rounded, color: violet)),
          ])));

  Widget section(String nom, [String? action, VoidCallback? f]) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
      child: Row(children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Expanded(child: Text(nom, style: st(17, clair))),
        if (action != null) GestureDetector(onTap: f, child: Text(action, style: st(13, accent))),
      ]));

  Widget pastille(Color c, IconData ic) => Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(color: c.withOpacity(0.18), borderRadius: BorderRadius.circular(15)),
      child: Icon(ic, color: c, size: 26));

  Widget tuile(Color c, IconData ic, String nom, String sous, VoidCallback f) => Presse(
      onTap: f,
      child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: verre(c),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            pastille(c, ic),
            const SizedBox(height: 12),
            Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(15, clair)),
            Text(sous, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: doux, fontSize: 12)),
          ])));

  Widget rang(Color c, IconData ic, String nom, String sous, VoidCallback f) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Presse(
          onTap: f,
          child: Container(
              padding: const EdgeInsets.all(14),
              decoration: verre(c),
              child: Row(children: [
                pastille(c, ic),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nom, style: st(15, clair)),
                  Text(sous, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: doux, fontSize: 12)),
                ])),
                Icon(Icons.chevron_right_rounded, color: doux),
              ]))));
}
