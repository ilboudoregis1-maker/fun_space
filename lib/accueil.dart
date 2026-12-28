import 'duo_classement.dart';
import 'communaute.dart' show PageMembres;
import 'dart:math' as mth;
import 'distant.dart';
import 'package:flutter/material.dart';
import 'commun.dart';
import 'compte.dart';
import 'journal.dart';
import 'prefere.dart';
import 'questions.dart';
import 'etat.dart';
import 'effets.dart';
import 'salle.dart';
import 'commu.dart';

class PageAccueil extends StatelessWidget {
  final ValueChanged<int> versOnglet;
  const PageAccueil(this.versOnglet, {super.key});

  @override
  Widget build(BuildContext context) => Stack(children: [
        const Positioned.fill(child: FondVivant()),
        ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 28), children: [
          banniere(),
          fete(),
          const SizedBox(height: 14),
          const BanniereDuos(),
          const SizedBox(height: 14),
          bienvenue(),
          const SizedBox(height: 14),
          jouer(context),
          section(t('Pour toi', 'For you')),
          rang(bleu, Icons.groups_2_rounded, t('Membres', 'Members'), t('Cherche et écris aux gens de Fun Space', 'Find and message people on Fun Space'), () => aller(context, const PageMembres())),
          rang(rose, Icons.forum_rounded, 'Questions', t('Réponses anonymes par lien', 'Anonymous replies by link'), () => aller(context, const PageQuestions())),
          rang(violet, Icons.menu_book_rounded, t('Mon journal intime', 'My private diary'), t('Comment s’est passée ta journée ?', 'How was your day?'), () => aller(context, const PageJournal())),
          section(t('La communauté', 'Community'), t('Tout voir', 'See all'), () => versOnglet(3)),
          if (posts.value.isEmpty)
            boite(Text(t('Aucune publication pour le moment. Lance la première avec le bouton +', 'No post yet. Start with the + button'), style: TextStyle(color: doux))),
          for (final p in posts.value.take(2)) cartePost(context, p),
        ]),
      ]);

  /// Bandeau du Nouvel An, affiché du 28 décembre au 15 janvier.
  Widget fete() {
    final d = DateTime.now();
    if (!((d.month == 12 && d.day >= 28) || (d.month == 1 && d.day <= 15))) return const SizedBox.shrink();
    const or = Color(0xFFFFD45A);
    return Container(
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B1470), Color(0xFF6A2FE0)])),
        child: Column(children: [
          const Text('🎆  👑  🎆', style: TextStyle(fontSize: 28)),
          const Text('2027', style: TextStyle(color: or, fontSize: 64, fontWeight: FontWeight.w900, height: 1.1, letterSpacing: 4)),
          Text(t('Bonne année !', 'Happy New Year!'), style: const TextStyle(color: Colors.white, fontSize: 22, fontStyle: FontStyle.italic, fontWeight: FontWeight.w700)),
        ]));
  }

  Widget bienvenue() {
    final h = DateTime.now().hour;
    final mom = h < 12 ? 'matin' : h < 18 ? 'apres-midi' : 'soir';
    final dist = [...?distantes['accueil ' + mom], ...?distantes['accueil tous']];
    final m = dist.isNotEmpty
        ? '${dist[mth.Random().nextInt(dist.length)]}'
        : h < 12 ? t('Débute bien la matinée', 'Have a great morning') : h < 18 ? t('Passe un bel après-midi', 'Have a lovely afternoon') : t('Passe une douce soirée', 'Have a sweet evening');
    final nom = pseudo.value;
    return Container(
        padding: const EdgeInsets.all(20),
        decoration: neon(bleu),
        child: Column(children: [
          Row(children: [
            CircleAvatar(radius: 32, backgroundColor: violet, child: Text(nom.isEmpty ? '?' : nom[0].toUpperCase(), style: st(28))),
            const SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('Bienvenue', 'Welcome'), style: const TextStyle(color: Colors.white70)),
              Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(24)),
            ])),
            ValueListenableBuilder<bool>(
                valueListenable: sonActif,
                builder: (_, on, __) => IconButton(onPressed: basculerSon, icon: Icon(on ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: Colors.white70))),
          ]),
          const Divider(color: Colors.white24, height: 24),
          Text(m, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, fontStyle: FontStyle.italic)),
        ]));
  }

  Widget banniere() => ValueListenableBuilder<bool>(
      valueListenable: horsLigne,
      builder: (_, h, __) => AnimatedSize(
          duration: const Duration(milliseconds: 300),
          child: !h
              ? const SizedBox(width: double.infinity)
              : Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFFB020).withOpacity(0.18), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFFFB020).withOpacity(0.5))),
                  child: Row(children: [
                    const Icon(Icons.wifi_off_rounded, size: 18),
                    Expanded(child: Text(t('Hors ligne : tu vois tes dernières publications. Les jeux en local marchent toujours.', 'Offline: showing your latest posts. Local games still work.'), style: TextStyle(color: clair, fontSize: 13))),
                    GestureDetector(onTap: recharger, child: Icon(Icons.refresh_rounded, color: accent)),
                  ]))));

  Widget jouer(BuildContext context) => Presse(
      onTap: () => aller(context, const PageSalle()),
      child: Container(
          padding: const EdgeInsets.all(18),
          decoration: verre(violet),
          child: Row(children: [
            Icon(Icons.groups_rounded, color: violet, size: 38),
            const SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('Jouer à plusieurs', 'Play together'), style: st(17, clair)),
              Text(t('En local ou en ligne', 'Local or online'), style: TextStyle(color: doux, fontSize: 13)),
            ])),
            CircleAvatar(backgroundColor: violet.withOpacity(0.15), child: Icon(Icons.play_arrow_rounded, color: violet)),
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
      decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
      child: Icon(ic, color: c, size: 26));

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
