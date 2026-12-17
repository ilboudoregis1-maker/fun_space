import 'dart:math';
import 'package:flutter/material.dart';
import 'commun.dart';
import 'gages.dart';
import 'salle.dart';

// Format : choix A|en~choix B|en~détail|en
const themesPrefere = <(String, IconData, Color, String)>[
  ('Amusant|Fun', Icons.emoji_emotions_rounded, Color(0xFFD9690F), '''
Voler|Fly~Être invisible|Be invisible~Un super-pouvoir pour toute la vie, sans retour.|One superpower for life, no going back.
Parler aux animaux|Talk to animals~Parler toutes les langues|Speak every language~Ton chien ou le monde entier ?|Your dog or the whole world?
Rire sans arrêt|Laugh non-stop~Chanter au lieu de parler|Sing instead of talking~Même pendant une réunion sérieuse.|Even in a serious meeting.
Avoir une queue|Have a tail~Avoir des ailes minuscules|Have tiny wings~Visible par tout le monde, tous les jours.|Everyone sees it, every day.
Être le plus drôle|Be the funniest~Être le plus malin|Be the smartest~Dans chaque groupe où tu entres.|In every group you join.
Vivre dans un dessin animé|Live in a cartoon~Vivre dans un jeu vidéo|Live in a video game~Avec ses règles et ses dangers.|With its rules and dangers.
Éternuer à chaque mensonge|Sneeze on every lie~Rougir à chaque compliment|Blush at every compliment~Impossible de le cacher.|You cannot hide it.
Danser dès qu’il y a de la musique|Dance whenever music plays~Imiter tous ceux qui parlent|Imitate everyone who talks~C’est plus fort que toi.|You cannot help it.'''),
  ('Amour|Love', Icons.favorite_rounded, Color(0xFFE11D72), '''
Un message chaque matin|A message every morning~Une grande surprise par mois|A big surprise each month~La régularité ou l’émotion forte ?|Consistency or big emotion?
Être aimé plus que tu n’aimes|Be loved more than you love~Aimer plus qu’on ne t’aime|Love more than you are loved~Pense à la vie de tous les jours.|Think about everyday life.
Un premier rendez-vous simple|A simple first date~Un premier rendez-vous luxueux|A luxury first date~Qu’est-ce qui montre le vrai visage ?|What shows the real person?
Un long câlin|A long hug~Un long baiser|A long kiss~Après une journée difficile.|After a hard day.
Tout savoir de son passé|Know all their past~Ne rien savoir du tout|Know nothing at all~La vérité peut piquer.|The truth can sting.
Vivre ensemble dans une petite maison|Live together in a small house~Vivre à distance, très riche|Live apart, very rich~Présence contre confort.|Presence versus comfort.
Qu’on te dise « je t’aime »|Hear “I love you”~Qu’on te le prouve sans le dire|Have it proven without words~Les mots ou les actes ?|Words or actions?
Un partenaire très jaloux|A very jealous partner~Un partenaire très distant|A very distant partner~Aucun n’est parfait, choisis.|Neither is perfect, pick one.'''),
  ('La vie|Life', Icons.spa_rounded, Color(0xFF0E9F6E), '''
Riche|Rich~Célèbre|Famous~L’argent discret ou la gloire ?|Quiet money or fame?
Revenir dans le passé|Go back in time~Voir le futur|See the future~Une seule fois.|Only once.
Un métier passion mal payé|A badly paid dream job~Un métier ennuyeux très bien payé|A dull well-paid job~Pendant vingt ans.|For twenty years.
La santé sans argent|Health without money~L’argent avec une santé fragile|Money with weak health~Réfléchis bien.|Think carefully.
Un seul vrai ami|One true friend~Cent copains|A hundred buddies~Le jour où tout va mal.|On the day everything goes wrong.
Lire les pensées|Read minds~Changer une erreur passée|Undo a past mistake~Lequel te changerait le plus ?|Which would change you more?
Sans téléphone un mois|No phone for a month~Sans musique un an|No music for a year~À partir de demain.|Starting tomorrow.
Vivre en ville|Live in the city~Vivre au village|Live in the village~Pour toute ta vie.|For your whole life.'''),
  ('Burkina|Burkina', Icons.public_rounded, Color(0xFF1D7A3E), '''
Riz gras|Fat rice~Tô sauce gombo|Tô with okra sauce~Ton seul plat pendant une semaine.|Your only dish for a week.
Bissap|Bissap~Gingembre|Ginger juice~Bien glacé, sous la chaleur.|Ice cold, in the heat.
Ouagadougou|Ouagadougou~Bobo-Dioulasso|Bobo-Dioulasso~Pour y habiter.|To live there.
Attiéké poisson|Attieke and fish~Poulet braisé|Grilled chicken~Le repas du samedi soir.|Saturday night dinner.
FESPACO|FESPACO film festival~SIAO|SIAO craft fair~Un seul cette année.|Only one this year.
Cascades de Banfora|Banfora falls~Pics de Sindou|Sindou peaks~Une journée d’excursion.|A day trip.
La moto|Motorbike~Le vélo|Bicycle~Pour tous tes trajets.|For every trip.
Saison des pluies|Rainy season~Harmattan|Harmattan~Toute l’année.|All year long.'''),
  ('Impossible|Impossible', Icons.local_fire_department_rounded, Color(0xFFB91C1C), '''
Toujours dire la vérité|Always tell the truth~Ne jamais la savoir|Never know it~Sans exception.|No exception.
Perdre tes photos|Lose your photos~Perdre tes contacts|Lose your contacts~Définitivement.|For good.
Avoir toujours chaud|Always feel hot~Avoir toujours faim|Always feel hungry~Même la nuit.|Even at night.
Être oublié de tous|Be forgotten by all~Tout oublier toi-même|Forget everything yourself~On recommence à zéro.|Start from zero.
Ne plus jamais mentir|Never lie again~Ne plus jamais te taire|Never keep quiet again~Imagine au travail.|Imagine at work.
Vivre 100 ans seul|Live 100 years alone~Vivre 50 ans entouré|Live 50 years surrounded~Durée ou chaleur ?|Length or warmth?
Gagner sans mérite|Win without merit~Perdre avec honneur|Lose with honour~Devant tout le monde.|In front of everyone.
Savoir la date de ta chance|Know your lucky day~Avoir la chance par surprise|Get luck by surprise~Attendre ou découvrir ?|Wait or discover?'''),
];

List<String> _lignes(String b) => b.trim().split('\n');
final preferences = [for (final e in themesPrefere) ..._lignes(e.$4)];

class PagePrefere extends StatefulWidget {
  const PagePrefere({super.key});
  @override
  State<PagePrefere> createState() => _W();
}

class _W extends State<PagePrefere> {
  int theme = 0;
  late List<String> serie;
  int k = 0;
  int? pris;
  List<int>? monde;
  bool horsLigne = false;

  @override
  void initState() {
    super.initState();
    choisirTheme(0);
  }

  void choisirTheme(int n) {
    theme = n;
    serie = _lignes(themesPrefere[n].$4)..shuffle(Random());
    k = 0;
    effacer();
  }

  void effacer() {
    pris = null;
    monde = null;
    horsLigne = false;
  }

  Future<void> voter(int n) async {
    if (pris != null) return;
    final cle = serie[k].split('~')[0];
    final question = serie[k];
    setState(() => pris = n);
    gagner(1);
    try {
      final r = await base.rpc('ano_voter', params: {'p_cle': cle, 'p_choix': n});
      if (mounted && question == serie[k]) setState(() => monde = [(r[0] as num).toInt(), (r[1] as num).toInt()]);
    } catch (_) {
      if (mounted && question == serie[k]) setState(() => horsLigne = true);
    }
  }

  void suivant() => setState(() {
        k = (k + 1) % serie.length;
        effacer();
      });

  Widget moitie(int n, List<String> p, Color c, IconData ic) {
    final total = monde == null ? 0 : monde![0] + monde![1];
    final part = total == 0 ? 0.0 : monde![n] / total;
    final choisi = pris == n;
    return Expanded(
        flex: pris == null ? 10 : (choisi ? 12 : 9),
        child: Presse(
            onTap: () => voter(n),
            child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: pris == null || choisi ? 1 : 0.65,
                child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    clipBehavior: Clip.antiAlias,
                    decoration: neon(c).copyWith(borderRadius: BorderRadius.circular(32), border: Border.all(color: choisi ? Colors.white : Colors.white24, width: choisi ? 4 : 1)),
                    child: Stack(children: [
                      Positioned(right: -18, bottom: -18, child: Icon(ic, size: 130, color: Colors.white12)),
                      Center(
                          child: SingleChildScrollView(
                              padding: const EdgeInsets.all(18),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Text(l(p[n]), textAlign: TextAlign.center, style: st(27)),
                                if (monde != null)
                                  TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0, end: part),
                                      duration: const Duration(milliseconds: 900),
                                      curve: Curves.easeOutCubic,
                                      builder: (_, v, __) => Column(children: [
                                            const SizedBox(height: 10),
                                            Text('${(v * 100).round()} %', style: st(38)),
                                            SizedBox(width: 180, child: ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: v, minHeight: 8, color: Colors.white, backgroundColor: Colors.white24))),
                                          ])),
                                if (choisi) Padding(padding: const EdgeInsets.only(top: 8), child: Text(t('TON CHOIX ✓', 'YOUR PICK ✓'), style: st(12))),
                              ]))),
                    ])))));
  }

  @override
  Widget build(BuildContext context) {
    final p = serie[k].split('~');
    final th = themesPrefere[theme];
    return Scaffold(
        appBar: AppBar(title: Text(t('Tu préfères ?', 'Would you rather?')), actions: [
          IconButton(tooltip: t('Jouer en ligne', 'Play online'), icon: const Icon(Icons.groups_rounded), onPressed: () => aller(context, const PageSalle())),
        ]),
        body: SafeArea(
            child: Column(children: [
          SizedBox(
              height: 64,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), children: [
                for (var n = 0; n < themesPrefere.length; n++)
                  Presse(
                      onTap: () => setState(() => choisirTheme(n)),
                      child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.all(6),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(color: n == theme ? themesPrefere[n].$3 : surface, borderRadius: BorderRadius.circular(26)),
                          child: Row(children: [
                            Icon(themesPrefere[n].$2, size: 20, color: n == theme ? Colors.white : themesPrefere[n].$3),
                            const SizedBox(width: 8),
                            Text(l(themesPrefere[n].$1), style: st(13, n == theme ? Colors.white : clair)),
                          ]))),
              ])),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: (k + 1) / serie.length, minHeight: 6, color: th.$3, backgroundColor: surface))),
          Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 4), child: Text(l(p[2]), textAlign: TextAlign.center, maxLines: 2, style: TextStyle(color: doux, fontSize: 14))),
          moitie(0, p, th.$3, th.$2),
          CircleAvatar(radius: 22, backgroundColor: surface, child: Text(t('OU', 'OR'), style: st(14, clair))),
          moitie(1, p, const Color(0xFF3B47C4), Icons.bolt_rounded),
          SizedBox(
              height: 26,
              child: Center(
                  child: Text(
                      monde != null
                          ? '${monde![0] + monde![1]} ${t('votes dans le monde', 'votes worldwide')}'
                          : horsLigne
                              ? t('Pourcentages indisponibles', 'Percentages unavailable')
                              : pris == null
                                  ? t('Touche ton camp', 'Tap your side')
                                  : '',
                      style: TextStyle(color: doux, fontSize: 12)))),
          Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Row(children: [
                IconButton.filledTonal(
                    tooltip: t('Expliquer et publier', 'Explain and post'),
                    onPressed: pris == null
                        ? null
                        : () => saisir(context, t('Pourquoi ce choix ?', 'Why this choice?'), (s) {
                              publier('${t('Je préfère', 'I’d rather')} : ${l(p[pris!])}. $s');
                              message(t('Choix publié', 'Choice posted'));
                            }),
                    icon: const Icon(Icons.forum_rounded)),
                const SizedBox(width: 10),
                Expanded(child: FilledButton(style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)), onPressed: suivant, child: Text(t('Suivant →', 'Next →')))),
              ])),
        ])));
  }
}
