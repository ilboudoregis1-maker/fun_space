import 'duo_classement.dart';
import 'communaute.dart' show PageMembres;
import 'dart:async';
import 'dart:math' as mth;
import 'wow.dart';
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
import 'magie.dart';
import 'inviter.dart';
import 'design2027.dart';

class PageAccueil extends StatelessWidget {
  final ValueChanged<int> versOnglet;
  const PageAccueil(this.versOnglet, {super.key});

  @override
  Widget build(BuildContext context) => Stack(children: [
        SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 28), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          banniere(),
          apparait(0, bienvenue()),
          const SizedBox(height: 14),
          apparait(1, fete()),
          const Rebours(),
          const SizedBox(height: 14),
          apparait(2, QuestionAccueil(() {
            versPublic.value++;
            versOnglet(3);
          })),
          const SizedBox(height: 14),
          apparait(2, Reflet(jouer(context))),
          const SizedBox(height: 12),
          apparait(3, Row(children: [
            tuile(bleu, Icons.groups_2_rounded, t('Membres', 'Members'), t('Trouve des gens', 'Find people'), () => aller(context, const PageMembres())),
            const SizedBox(width: 12),
            tuile(rose, Icons.forum_rounded, 'Questions', t('Réponses anonymes', 'Anonymous replies'), () => aller(context, const PageQuestions())),
          ])),
          const SizedBox(height: 12),
          apparait(4, Row(children: [
            tuile(violet, Icons.menu_book_rounded, t('Journal', 'Diary'), t('Ta journée', 'Your day'), () => aller(context, const PageJournal())),
            const SizedBox(width: 12),
            tuile(const Color(0xFF00A8C6), Icons.sports_esports_rounded, t('Jeux', 'Games'), t('Tout explorer', 'Explore all'), () => versOnglet(1)),
          ])),
          section(t('Les meilleurs duos', 'Top duos')),
          const Reflet(BanniereDuos()),
          const InviterAmis(),
          section(t('La communauté', 'Community'), t('Tout voir', 'See all'), () => versOnglet(3)),
          if (posts.value.isEmpty)
            boite(Text(t('Aucune publication pour le moment. Lance la première avec le bouton +', 'No post yet. Start with the + button'), style: TextStyle(color: doux))),
          for (final p in posts.value.take(2)) cartePost(context, p),
        ])),
      ]);

  Widget apparait(int rang, Widget enfant) => Surgit(rang, enfant);

  Widget tuile(Color c, IconData ic, String nom, String sous, VoidCallback f) => Expanded(
      child: Presse(
          onTap: f,
          child: Container(
              height: 124,
              padding: const EdgeInsets.all(14),
              decoration: verre(c),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                pastille(c, ic),
                const Spacer(),
                Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: st(15, clair)),
                Text(sous, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: doux, fontSize: 11)),
              ]))));

  /// Bandeau du Nouvel An, affiché du 28 décembre au 15 janvier.
  Widget fete() {
    final d = DateTime.now();
    if (!((d.month == 12 && d.day >= 28) || (d.month == 1 && d.day <= 15))) return const SizedBox.shrink();
    return Carte2027(t('Bonne année, la magie commence !', 'Happy New Year, let the magic begin!'));
  }

  Widget bienvenue() {
    final h = DateTime.now().hour;
    final mom = h < 12 ? 'matin' : h < 18 ? 'apres-midi' : 'soir';
    final dist = [...?distantes['accueil ' + mom], ...?distantes['accueil tous']];
    final m = dist.isNotEmpty
        ? '${dist[mth.Random().nextInt(dist.length)]}'
        : h < 12 ? t('Débute bien la matinée', 'Have a great morning') : h < 18 ? t('Passe un bel après-midi', 'Have a lovely afternoon') : t('Passe une douce soirée', 'Have a sweet evening');
    final nom = pseudo.value;
    return Row(children: [
      CircleAvatar(radius: 26, backgroundColor: violet, child: Text(nom.isEmpty ? '?' : nom[0].toUpperCase(), style: st(22))),
      const SizedBox(width: 12),
      Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${t('Salut', 'Hi')} $nom', maxLines: 1, overflow: TextOverflow.ellipsis, style: st(20, clair)),
        Text(m, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: doux, fontSize: 13)),
      ])),
      ValueListenableBuilder<bool>(
          valueListenable: sonActif,
          builder: (_, on, __) => IconButton(onPressed: basculerSon, icon: Icon(on ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: accent))),
    ]);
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
          padding: const EdgeInsets.all(20),
          decoration: neon(bleu),
          child: Row(children: [
            const Icon(Icons.groups_rounded, color: Colors.white, size: 44),
            const SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('Jouer à plusieurs', 'Play together'), style: st(19)),
              Text(t('En local ou en ligne', 'Local or online'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ])),
            CircleAvatar(radius: 24, backgroundColor: Colors.white, child: Icon(Icons.play_arrow_rounded, color: bleu, size: 30)),
          ])));

  Widget section(String nom, [String? action, VoidCallback? f]) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
      child: Row(children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Expanded(child: Align(alignment: Alignment.centerLeft, child: Reflet(Text(nom, style: st(19, accent))))),
        if (action != null) GestureDetector(onTap: f, child: Text(action, style: st(13, accent))),
      ]));

  Widget pastille(Color c, IconData ic) => Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
      child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1400),
          curve: Curves.elasticOut,
          builder: (_, v, __) => Transform.rotate(angle: (1 - v) * 3, child: Transform.scale(scale: v, child: Icon(ic, color: c, size: 28)))));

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

class Rebours extends StatefulWidget {
  const Rebours({super.key});
  @override
  State<Rebours> createState() => _Rebours();
}

class _Rebours extends State<Rebours> {
  late final Timer minuteur;

  @override
  void initState() {
    super.initState();
    minuteur = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    minuteur.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = DateTime(2027).difference(DateTime.now());
    if (r.isNegative) return const SizedBox.shrink();
    Widget bloc(int n, String nom, Color c) => Expanded(
        child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: verre(c),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('$n'.padLeft(2, '0'), style: st(22, c)),
              Text(nom, style: TextStyle(color: doux, fontSize: 11)),
            ])));
    return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(children: [
          bloc(r.inDays, t('jours', 'days'), bleu),
          bloc(r.inHours % 24, t('heures', 'hours'), violet),
          bloc(r.inMinutes % 60, 'min', rose),
          bloc(r.inSeconds % 60, 'sec', const Color(0xFF00A8C6)),
        ]));
  }
}
