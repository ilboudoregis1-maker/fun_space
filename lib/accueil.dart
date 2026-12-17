import 'package:flutter/material.dart';
import 'commun.dart';
import 'contenu.dart';
import 'gages.dart';
import 'defis.dart';
import 'jeux.dart';

class PageAccueil extends StatelessWidget {
  final ValueChanged<int> versOnglet;
  const PageAccueil(this.versOnglet, {super.key});

  @override
  Widget build(BuildContext context) {
    final duJour = defis[DateTime.now().difference(DateTime(2026)).inDays.abs() % defis.length];
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 20), children: [
      entete(),
      Apparait(Container(
          padding: const EdgeInsets.all(20),
          decoration: neon(bleu),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Salut 👋', 'Hi 👋'), style: st(14, cyan)),
                Text(pseudo.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(24)),
                Text(t('Joue • Échange • Partage', 'Play • Chat • Share'), style: st(13, clair)),
              ])),
              Flotte(img('rocket', 84)),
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
          onTap: () => aller(context, const PageDefis()),
          child: Container(
              padding: const EdgeInsets.all(16),
              decoration: verre(ambre),
              child: Row(children: [
                const Icon(Icons.bolt_rounded, color: ambre, size: 38),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t('DÉFI DU JOUR', 'DAILY DARE'), style: st(11, ambre)),
                  Text(l(duJour), style: st(16, clair)),
                ])),
                const Icon(Icons.chevron_right_rounded, color: doux),
              ])))),
      titre(t('Explorer', 'Explore')),
      GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: [
            tuile(vert, 'game_die', t('La roue', 'The wheel'), t('Personnalisable', 'Customisable'), () => versOnglet(1)),
            tuile(bleu, 'speech_balloon', t('Questions', 'Questions'), t('4 thèmes', '4 themes'), () => aller(context, const PageQuestions())),
            tuile(rose, 'fire', t('Défis', 'Dares'), t('Chrono + points', 'Timer + points'), () => aller(context, const PageDefis())),
            tuile(violet, 'trophy', 'Quiz', t('Culture générale', 'General knowledge'), () => aller(context, const PageQuiz())),
            tuile(const Color(0xFFFF8A1F), 'video_game', t('Tu préfères ?', 'Would you rather?'), t('Choisis ton camp', 'Pick a side'), () => aller(context, const PagePrefere())),
            tuile(const Color(0xFF0E9FB5), 'busts_in_silhouette', t('Communauté', 'Community'), t('Partage et réagis', 'Share and react'), () => versOnglet(3)),
          ]),
      titre(t('Activité récente 🔥', 'Recent activity 🔥')),
      if (posts.value.isEmpty)
        boite(Text(t('Aucune publication pour le moment. Lance la première avec le bouton +', 'No post yet. Start with the + button'), style: const TextStyle(color: doux))),
      for (final p in posts.value.take(3))
        boite(ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(backgroundColor: violet, child: Text(p.auteur.isEmpty ? '?' : p.auteur[0], style: st(18))),
            title: Text(p.auteur, style: st(14, clair)),
            subtitle: Text('${p.texte}\n❤️ ${p.likes}   💬 ${p.com.length}')), violet),
    ]);
  }

  Widget tuile(Color c, String image, String nom, String sous, VoidCallback f) => Presse(
      onTap: f,
      child: Container(
          padding: const EdgeInsets.all(12),
          decoration: neon(c),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Align(alignment: Alignment.topRight, child: LayoutBuilder(builder: (_, b) => img(image, b.maxHeight.clamp(24.0, 64.0).toDouble())))),
            Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(16)),
            Text(sous, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ])));
}
