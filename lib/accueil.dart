import 'maquette.dart';
import 'art_an.dart';
import 'an_deco.dart';
import 'noel_deco.dart';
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
  Widget build(BuildContext context) => Stack(children: [const Positioned.fill(child: FondVivant()), const Positioned.fill(child: VillageNoel()), const Positioned.fill(child: FondAn()), ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 28), children: [if (estAn) MaquetteAn(nom: pseudo.value, fr: t('fr', 'en') == 'fr', duos: const BanniereDuos(), salut: message(), jouer: jouer(context), membres: () => aller(context, const PageMembres())) else ...[BanniereAn(child: ArtDuos(child: DecoCarte(neige: true, sapin: true, child: const BanniereDuos()))), const SizedBox(height: 14),
        banniere(),
        Apparait(DecoCarte(neige: true, bonhomme: true, cadeaux: true, bonnet: const Offset(14, 0), child: ArtSalut(child: salut()))),
        const SizedBox(height: 14),
        Apparait(delai: 80, DecoCarte(bonnet: const Offset(12, -2), child: jouer(context))),
        section(t('Pour toi', 'For you')),
        rang(bleu, Icons.groups_2_rounded, t('Membres', 'Members'), t('Cherche et écris aux gens de Fun Space', 'Find and message people on Fun Space'), () => aller(context, const PageMembres())),
        ], rang(rose, Icons.forum_rounded, 'Questions', t('Réponses anonymes par lien', 'Anonymous replies by link'), () => aller(context, const PageQuestions())),
        rang(violet, Icons.menu_book_rounded, t('Mon journal intime', 'My private diary'), t('Comment s’est passée ta journée ?', 'How was your day?'), () => aller(context, const PageJournal())),
        section(t('La communauté', 'Community'), t('Tout voir', 'See all'), () => versOnglet(3)),
        if (posts.value.isEmpty)
          boite(Text(t('Aucune publication pour le moment. Lance la première avec le bouton +', 'No post yet. Start with the + button'), style: TextStyle(color: doux))),
        for (final p in posts.value.take(2)) cartePost(context, p),
      ])]);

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

  String message() {
    final h = DateTime.now().hour;
    final mom = h < 12 ? 'matin' : h < 18 ? 'apres-midi' : 'soir';
    final dist = [...?distantes['accueil ' + mom], ...?distantes['accueil tous']];
    if (dist.isNotEmpty) return '${dist[mth.Random().nextInt(dist.length)]}';
    return h < 12 ? t('Débute bien la matinée', 'Have a great morning') : h < 18 ? t('Passe un bel après-midi', 'Have a lovely afternoon') : t('Passe une douce soirée', 'Have a sweet evening');
  }

  Widget salut() {
    final h = DateTime.now().hour;
    final m0 = h < 12 ? t('Débute bien la matinée', 'Have a great morning') : h < 18 ? t('Passe un bel après-midi', 'Have a lovely afternoon') : t('Passe une douce soirée', 'Have a sweet evening');
    final mom = h < 12 ? 'matin' : h < 18 ? 'apres-midi' : 'soir';
    final dist = [...?distantes['accueil ' + mom], ...?distantes['accueil tous']];
    final m = dist.isEmpty ? m0 : dist[mth.Random().nextInt(dist.length)];
    final nom = pseudo.value;
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: neon(bleu),
        child: Column(children: [
          Row(children: [
            Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), gradient: const LinearGradient(colors: [Color(0xFF7B2FFF), Color(0xFFF0309A)])),
                child: Text(nom.isEmpty ? '?' : nom[0].toUpperCase(), style: st(28))),
            const SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('Bienvenue', 'Welcome'), style: const TextStyle(color: Colors.white70, fontSize: 14)),
              Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(24)),
            ])),
            const Flotte(Icon(Icons.rocket_launch_rounded, color: cyan, size: 38)),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            const Spacer(),
            ValueListenableBuilder<bool>(
                valueListenable: sonActif,
                builder: (_, on, __) => GestureDetector(
                    onTap: basculerSon,
                    child: Padding(padding: const EdgeInsets.only(left: 10), child: Icon(on ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: Colors.white70, size: 20)))),
          ]),
          const SizedBox(height: 12),
          Text(estNoel ? t('Joyeux Noël ! ⭐', 'Have a merry Christmas! ⭐') : '$m', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ]));
  }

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

  Widget tuile(Color c, IconData ic, String nom, String sous, VoidCallback f) => Presse(
      onTap: f,
      child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: verre(c),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            pastille(c, ic),
            const SizedBox(height: 14),
            Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(15, clair)),
            const SizedBox(height: 2),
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
