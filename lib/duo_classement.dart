// FUN·SPACE — Meilleurs amis / Meilleurs couples
// Module autonome : classement, bannière d'accueil, sections d'accueil et jeu « Synchro » à deux (en ligne).
//
// Dépend de : commun.dart (t, clair, doux, surface, accent, fond, Apparait, Flotte),
//             compte.dart / commun.dart (base = client Supabase, pseudo = ValueNotifier<String>).
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'compte.dart';

const _violet = Color(0xFF7B2FFF);
const _rose = Color(0xFFF0309A);
const _orange = Color(0xFFFF8A1F);

TextStyle _w(double taille, {Color color = Colors.white, FontWeight poids = FontWeight.w800, double? espace}) =>
    TextStyle(color: color, fontSize: taille, fontWeight: poids, letterSpacing: espace);

List<Color> _couleurs(String type) => type == 'couple' ? const [_rose, _violet] : const [_orange, _rose];

String _codeAleatoire() {
  const l = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final r = Random.secure();
  return List.generate(5, (_) => l[r.nextInt(l.length)]).join();
}

// ─────────────────────────── Classement ───────────────────────────

class _Duo {
  final String cle;
  String a, b;
  int best = 0, parties = 0, somme = 0;
  _Duo(this.cle, this.a, this.b);
  double get moy => parties == 0 ? 0 : somme / parties;

  /// Note de classement : 60 % meilleur score + 40 % moyenne + bonus de régularité (10 parties max).
  int get note => (best * 0.6 + moy * 0.4 + min(parties, 10) * 1.5).round();
  bool contient(String n) => a == n || b == n;
}

Future<List<_Duo>> _classement(String type) async {
  final r = await base.from('fs_duo_scores').select('duo_key,nom_a,nom_b,pct').eq('type', type).order('created_at', ascending: false).limit(400);
  final m = <String, _Duo>{};
  for (final x in (r as List)) {
    final k = '${x['duo_key']}';
    final p = (x['pct'] as num).toInt();
    final d = m.putIfAbsent(k, () => _Duo(k, '${x['nom_a']}', '${x['nom_b']}'));
    d.parties++;
    d.somme += p;
    if (p > d.best) d.best = p;
  }
  final l = m.values.toList()..sort((x, y) => y.note.compareTo(x.note));
  return l;
}

// ─────────────────────── Bannière en haut de l'accueil ───────────────────────

class BanniereDuos extends StatefulWidget {
  const BanniereDuos({super.key});
  @override
  State<BanniereDuos> createState() => _BanniereEtat();
}

class _BanniereEtat extends State<BanniereDuos> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  final Map<String, _Duo?> tops = {};
  int vue = 0;
  Timer? tm;

  @override
  void initState() {
    super.initState();
    charger();
    tm = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() => vue = 1 - vue);
    });
  }

  @override
  void dispose() {
    tm?.cancel();
    c.dispose();
    super.dispose();
  }

  Future<void> charger() async {
    for (final ty in ['amis', 'couple']) {
      try {
        final l = await _classement(ty);
        tops[ty] = l.isEmpty ? null : l.first;
      } catch (_) {
        tops[ty] = null;
      }
    }
    if (mounted) setState(() {});
  }

  Widget carte(String ty) {
    final couple = ty == 'couple';
    final d = tops[ty];
    final cols = _couleurs(ty);
    final titre = couple ? t('MEILLEUR COUPLE', 'BEST COUPLE') : t('MEILLEURS AMIS', 'BEST FRIENDS');
    final phrase = couple ? t('sont le meilleur couple sur FUN·SPACE', 'are the best couple on FUN·SPACE') : t('sont les meilleurs amis sur FUN·SPACE', 'are the best friends on FUN·SPACE');
    return Container(
        key: ValueKey(ty),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: cols),
            borderRadius: BorderRadius.circular(26),
            boxShadow: [BoxShadow(color: cols[0].withOpacity(0.35), blurRadius: 18, offset: const Offset(0, 8))]),
        child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Stack(children: [
              Positioned.fill(
                  child: IgnorePointer(
                      child: AnimatedBuilder(
                          animation: c,
                          builder: (_, __) => FractionallySizedBox(
                              alignment: Alignment(-1.6 + 3.2 * c.value, 0),
                              widthFactor: 0.25,
                              child: Transform.rotate(angle: 0.3, child: Container(color: Colors.white.withOpacity(0.10))))))),
              Row(children: [
                AnimatedBuilder(
                    animation: c,
                    builder: (_, __) => Transform.translate(offset: Offset(0, -7 * sin(c.value * 2 * pi).abs()), child: Icon(couple ? Icons.favorite_rounded : Icons.handshake_rounded, size: 46, color: Colors.white))),
                const SizedBox(width: 14),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(titre, style: _w(11, color: Colors.white70, espace: 3)),
                  const SizedBox(height: 4),
                  if (d != null) ...[
                    Text('${d.a} & ${d.b}', maxLines: 1, overflow: TextOverflow.ellipsis, style: _w(20)),
                    Text(phrase, maxLines: 2, overflow: TextOverflow.ellipsis, style: _w(13, color: Colors.white, poids: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(t('Défie-les et détrône-les : dépasse ${d.best} %', 'Challenge them: beat ${d.best}%'), style: _w(12, color: Colors.white70, poids: FontWeight.w700)),
                  ] else ...[
                    Text(t('Aucun duo au sommet', 'No duo on top yet'), style: _w(19)),
                    Text(couple ? t('Soyez le premier couple du classement !', 'Be the first couple on the board!') : t('Soyez les premiers amis du classement !', 'Be the first friends on the board!'),
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: _w(13, poids: FontWeight.w600)),
                  ],
                ])),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white),
              ]),
            ])));
  }

  @override
  Widget build(BuildContext context) {
    final ty = vue == 0 ? 'amis' : 'couple';
    return GestureDetector(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PageDuoClassement(type: ty))).then((_) => charger()),
        child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 700),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (w, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0.15, 0), end: Offset.zero).animate(a), child: w)),
            child: carte(ty)));
  }
}

// ─────────────────── Les deux cartes qui remplacent la section « Jeux » ───────────────────

class SectionsDuos extends StatelessWidget {
  const SectionsDuos({super.key});

  Widget carte(BuildContext context, String ty, int delai) {
    final couple = ty == 'couple';
    final cols = _couleurs(ty);
    return Expanded(
        child: Apparait(
            GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PageDuoClassement(type: ty))),
                child: Container(
                    height: 112,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: cols),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [BoxShadow(color: cols[0].withOpacity(0.32), blurRadius: 16, offset: const Offset(0, 8))]),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
                      Flotte(Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle), child: Icon(couple ? Icons.favorite_rounded : Icons.handshake_rounded, color: Colors.white, size: 30))),
                      const SizedBox(height: 6),
                      Text(couple ? t('Meilleurs couples', 'Best couples') : t('Meilleurs amis', 'Best friends'), textAlign: TextAlign.center, style: _w(15)),
                      const SizedBox(height: 2),
                      Text(couple ? t('Jouez à deux, grimpez au classement', 'Play together, climb the ranks') : t('Prouvez que vous vous connaissez', 'Prove you know each other'),
                          textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: _w(11, color: Colors.white70, poids: FontWeight.w600)),
                    ]))),
            delai: delai));
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Container(width: 4, height: 20, decoration: BoxDecoration(color: _violet, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 8),
              Text(t('Duos', 'Duos'), style: _w(20, color: clair)),
            ])),
        Row(children: [carte(context, 'amis', 0), const SizedBox(width: 12), carte(context, 'couple', 120)]),
      ]);
}

// ─────────────────────────── Page classement + inscription ───────────────────────────

class PageDuoClassement extends StatefulWidget {
  final String type; // 'amis' ou 'couple'
  const PageDuoClassement({super.key, required this.type});
  @override
  State<PageDuoClassement> createState() => _PageDuoEtat();
}

class _PageDuoEtat extends State<PageDuoClassement> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  final code = TextEditingController();
  List<_Duo>? liste;
  bool erreur = false;

  bool get couple => widget.type == 'couple';

  @override
  void initState() {
    super.initState();
    charger();
  }

  @override
  void dispose() {
    c.dispose();
    code.dispose();
    super.dispose();
  }

  Future<void> charger() async {
    try {
      final l = await _classement(widget.type);
      if (mounted) setState(() {
            liste = l;
            erreur = false;
          });
    } catch (_) {
      if (mounted) setState(() => erreur = true);
    }
  }

  void ouvrir(String cd) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PageSynchroDuo(code: cd, type: widget.type))).then((_) => charger());

  String get codeSaisi => code.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  Widget hero() {
    final cols = _couleurs(widget.type);
    return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: cols),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [BoxShadow(color: cols[0].withOpacity(0.35), blurRadius: 22, offset: const Offset(0, 10))]),
        child: Row(children: [
          AnimatedBuilder(
              animation: c,
              builder: (_, __) => Transform.rotate(angle: sin(c.value * 2 * pi) * 0.12, child: Transform.scale(scale: 1 + 0.06 * sin(c.value * 4 * pi), child: Icon(couple ? Icons.favorite_rounded : Icons.handshake_rounded, size: 62, color: Colors.white)))),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(couple ? t('MEILLEURS COUPLES', 'BEST COUPLES') : t('MEILLEURS AMIS', 'BEST FRIENDS'), style: _w(22)),
            const SizedBox(height: 4),
            Text(
                couple
                    ? t('Jouez à deux au jeu Synchro. Votre score entre au classement de FUN·SPACE.', 'Play Synchro together. Your score enters the FUN·SPACE ranking.')
                    : t('Jouez à deux au jeu Synchro. Votre score entre au classement de FUN·SPACE.', 'Play Synchro together. Your score enters the FUN·SPACE ranking.'),
                style: _w(13, poids: FontWeight.w600, color: Colors.white)),
          ])),
        ]));
  }

  Widget actions() => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(26), border: Border.all(color: _violet.withOpacity(0.18))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t('Inscrivez votre duo', 'Register your duo'), style: _w(17, color: clair)),
        const SizedBox(height: 4),
        Text(t('Chacun sur son téléphone : l’un crée la salle, l’autre la rejoint avec le code.', 'Each on their own phone: one creates the room, the other joins with the code.'), style: TextStyle(color: doux, fontSize: 13)),
        const SizedBox(height: 12),
        _Bouton(t('Créer une salle', 'Create a room'), _couleurs(widget.type), Icons.add_rounded, () => ouvrir(_codeAleatoire())),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: TextField(
                  controller: code,
                  maxLength: 5,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')), TextInputFormatter.withFunction((o, n) => n.copyWith(text: n.text.toUpperCase()))],
                  style: TextStyle(color: clair, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 8),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(counterText: '', hintText: t('CODE', 'CODE'), hintStyle: TextStyle(color: doux.withOpacity(0.5), letterSpacing: 4), contentPadding: const EdgeInsets.symmetric(vertical: 12)))),
          const SizedBox(width: 10),
          AnimatedScale(
              scale: codeSaisi.length == 5 ? 1 : 0.9,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              child: FilledButton.icon(onPressed: codeSaisi.length == 5 ? () => ouvrir(codeSaisi) : null, icon: const Icon(Icons.login_rounded), label: Text(t('Rejoindre', 'Join')))),
        ]),
      ]));

  Widget regle() => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _violet.withOpacity(0.08), borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t('Comment on classe les duos', 'How duos are ranked'), style: _w(14, color: clair)),
        const SizedBox(height: 6),
        Text(
            t('Chaque partie compte 10 manches. Vous gagnez des points quand vous faites le même choix et quand vous devinez celui de l’autre. La note du duo = 60 % de votre meilleur score + 40 % de votre moyenne + un bonus de régularité (jusqu’à 10 parties). Le n°1 est affiché en haut de l’accueil.',
                'A game has 10 rounds. You earn points when you pick the same thing and when you guess the other’s pick. Duo rating = 60% best score + 40% average + a consistency bonus (up to 10 games). The #1 duo is shown at the top of the home page.'),
            style: TextStyle(color: doux, fontSize: 12.5, height: 1.35)),
      ]));

  Widget ligne(int i, _Duo d) {
    final moi = d.contient(pseudo.value);
    final medaille = '${i + 1}';
    final cols = _couleurs(widget.type);
    return Apparait(
        Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: moi ? cols[0] : _violet.withOpacity(0.12), width: moi ? 2 : 1),
                boxShadow: i == 0 ? [BoxShadow(color: cols[0].withOpacity(0.25), blurRadius: 14)] : null),
            child: Row(children: [
              SizedBox(width: 38, child: Text(medaille, textAlign: TextAlign.center, style: TextStyle(fontSize: i < 3 ? 26 : 17, color: doux, fontWeight: FontWeight.w900))),
              const SizedBox(width: 8),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${d.a} & ${d.b}', maxLines: 1, overflow: TextOverflow.ellipsis, style: _w(16, color: clair)),
                Text(t('Meilleur ${d.best} % · ${d.parties} partie(s)', 'Best ${d.best}% · ${d.parties} game(s)'), style: TextStyle(color: doux, fontSize: 12)),
              ])),
              Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(gradient: LinearGradient(colors: cols), borderRadius: BorderRadius.circular(14)),
                  child: Text('${d.note}', style: _w(16))),
            ])),
        delai: 40 * min(i, 8));
  }

  @override
  Widget build(BuildContext context) {
    final l = liste;
    return Scaffold(
        appBar: AppBar(title: Text(couple ? t('Meilleurs couples', 'Best couples') : t('Meilleurs amis', 'Best friends')), backgroundColor: Colors.transparent),
        body: DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [fond, Color.lerp(fond, _violet, 0.09)!])),
            child: SafeArea(
                child: RefreshIndicator(
                    onRefresh: charger,
                    child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 28), children: [
                      Apparait(hero()),
                      const SizedBox(height: 14),
                      Apparait(actions(), delai: 100),
                      const SizedBox(height: 14),
                      Row(children: [
                        Text(t('Classement', 'Ranking'), style: _w(20, color: clair)),
                        const Spacer(),
                        IconButton(onPressed: charger, icon: Icon(Icons.refresh_rounded, color: doux)),
                      ]),
                      if (erreur)
                        Padding(padding: const EdgeInsets.all(20), child: Text(t('Impossible de charger le classement. Tire pour réessayer.', 'Could not load the ranking. Pull to retry.'), textAlign: TextAlign.center, style: TextStyle(color: doux)))
                      else if (l == null)
                        const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator()))
                      else if (l.isEmpty)
                        Padding(padding: const EdgeInsets.all(20), child: Text(t('Aucun duo pour l’instant. Soyez les premiers !', 'No duo yet. Be the first!'), textAlign: TextAlign.center, style: TextStyle(color: doux, fontSize: 15)))
                      else
                        for (var i = 0; i < min(l.length, 20); i++) ligne(i, l[i]),
                      const SizedBox(height: 10),
                      regle(),
                    ])))));
  }
}

class _Bouton extends StatelessWidget {
  final String texte;
  final List<Color> cols;
  final IconData ico;
  final VoidCallback onTap;
  const _Bouton(this.texte, this.cols, this.ico, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: onTap,
      child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(gradient: LinearGradient(colors: cols), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: cols[0].withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 5))]),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(ico, color: Colors.white), const SizedBox(width: 8), Text(texte, style: _w(16))])));
}

// ─────────────────────────── Le jeu « Synchro » ───────────────────────────

class _Q {
  final String qf, af, bf, qe, ae, be;
  const _Q(this.qf, this.af, this.bf, this.qe, this.ae, this.be);
  String get q => t(qf, qe);
  String opt(int i) => i == 0 ? t(af, ae) : t(bf, be);
}

const _qAmis = <_Q>[
  _Q('Plan du week-end ?', 'Soirée jeux à la maison', 'Sortie en ville', 'Weekend plan?', 'Game night at home', 'Going out in town'),
  _Q('Au restaurant, tu prends…', 'Un plat que je connais', 'Un plat inconnu', 'At the restaurant you order…', 'A dish I know', 'Something new'),
  _Q('Pour voyager…', 'Plage et repos', 'Aventure et visites', 'To travel…', 'Beach and rest', 'Adventure and sights'),
  _Q('Tu es plutôt…', 'Lève-tôt', 'Couche-tard', 'You are more of a…', 'Early bird', 'Night owl'),
  _Q('Un super-pouvoir ?', 'Voler', 'Être invisible', 'A superpower?', 'Fly', 'Be invisible'),
  _Q('Tu préfères recevoir…', 'Un message vocal', 'Un message écrit', 'You prefer getting…', 'A voice note', 'A text'),
  _Q('Musique en voiture ?', 'Hits du moment', 'Vieux classiques', 'Car music?', 'Current hits', 'Old classics'),
  _Q('Ton secret…', 'Je le garde pour moi', 'Je le confie à un ami', 'Your secret…', 'I keep it to myself', 'I tell a friend'),
  _Q('Foot ou musique ?', 'Match de foot', 'Concert', 'Football or music?', 'Football match', 'Concert'),
  _Q('Quand tu es en retard…', 'Je préviens avant', 'J’arrive avec le sourire', 'When you are late…', 'I warn in advance', 'I show up smiling'),
];

const _qCouple = <_Q>[
  _Q('Soirée idéale ?', 'Film à deux à la maison', 'Dîner au restaurant', 'Ideal evening?', 'Movie at home', 'Dinner out'),
  _Q('Un cadeau…', 'Une surprise', 'Ce que j’ai demandé', 'A gift…', 'A surprise', 'Something I asked for'),
  _Q('Se dire « je t’aime »…', 'Tout le temps', 'Aux grands moments', 'Saying “I love you”…', 'All the time', 'At big moments'),
  _Q('Voyage à deux…', 'Planifié à l’avance', 'Improvisé', 'Trip for two…', 'Planned ahead', 'Improvised'),
  _Q('Après une dispute…', 'On en parle tout de suite', 'On laisse retomber', 'After an argument…', 'Talk right away', 'Cool off first'),
  _Q('Le matin…', 'Câlin au lit', 'Petit-déj ensemble', 'Morning…', 'Cuddle in bed', 'Breakfast together'),
  _Q('Un message d’amour…', 'Plein d’emojis', 'Court et direct', 'A love text…', 'Full of emojis', 'Short and direct'),
  _Q('Anniversaire…', 'Grande fête', 'Moment intime', 'Birthday…', 'Big party', 'Intimate moment'),
  _Q('En cuisine…', 'Je cuisine pour toi', 'On cuisine ensemble', 'In the kitchen…', 'I cook for you', 'We cook together'),
  _Q('Dans 10 ans…', 'Maison au calme', 'Vie en ville', 'In 10 years…', 'Quiet house', 'City life'),
];

class PageSynchroDuo extends StatefulWidget {
  final String code, type;
  const PageSynchroDuo({super.key, required this.code, required this.type});
  @override
  State<PageSynchroDuo> createState() => _SynchroEtat();
}

class _SynchroEtat extends State<PageSynchroDuo> with TickerProviderStateMixin {
  static const nb = 10;
  RealtimeChannel? canal;
  late final List<_Q> qs;
  late final AnimationController pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat(reverse: true);
  final int arrivee = DateTime.now().millisecondsSinceEpoch;
  late final String maCle;
  String moi = '', monId = '';
  List<Map<String, dynamic>> presents = [];
  Map<String, dynamic>? partenaire;
  bool connecte = false, pleine = false, revele = false, chef = false;
  String phase = 'attente'; // attente, compte, jeu, fin
  int compte = 3, manche = 0;
  int? choixA;
  final Map<int, Map<String, List<int>>> reps = {};
  Timer? tmCompte, tmRevele;
  int? rang;
  _Duo? leader, monDuo;
  bool classementPret = false;
  String? erreurSauve;

  bool get couple => widget.type == 'couple';

  @override
  void initState() {
    super.initState();
    moi = pseudo.value;
    monId = base.auth.currentUser?.id ?? '';
    maCle = '$monId#$arrivee';
    final source = couple ? _qCouple : _qAmis;
    final graine = widget.code.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
    qs = [...source]..shuffle(Random(graine));
    connecter();
  }

  @override
  void dispose() {
    tmCompte?.cancel();
    tmRevele?.cancel();
    pulse.dispose();
    if (canal != null) base.removeChannel(canal!);
    super.dispose();
  }

  // ── Réseau (même mécanique que Tour de Défis) ──

  void connecter() {
    final c = base.channel('duo-${widget.code}');
    canal = c;
    c.onBroadcast(
        event: 'rep',
        callback: (p) {
          final brut = p['payload'] is Map ? p['payload'] as Map : p;
          recevoir(Map<String, dynamic>.from(brut));
        }).onPresenceSync((_) {
      final vus = <String>{};
      final l = <Map<String, dynamic>>[];
      for (final s in c.presenceState()) {
        for (final p in s.presences) {
          final m = Map<String, dynamic>.from(p.payload);
          if (vus.add('${m['cle']}')) l.add(m);
        }
      }
      l.sort((a, b) => (a['t'] as num).compareTo(b['t'] as num));
      if (!mounted) return;
      final deux = l.take(2).toList();
      final dedans = deux.any((p) => p['cle'] == maCle);
      final nouveau = deux.length > presents.length;
      setState(() {
        presents = deux;
        pleine = !dedans;
        if (partenaire == null && deux.length == 2 && dedans) {
          partenaire = deux.firstWhere((p) => p['cle'] != maCle);
          chef = arrivee <= (partenaire!['t'] as num).toInt();
        }
      });
      if (nouveau) renvoyer();
      if (phase == 'attente' && partenaire != null && !pleine) demarrer();
    }).subscribe((status, [erreur]) async {
      if (!mounted) return;
      final ok = status == RealtimeSubscribeStatus.subscribed;
      setState(() => connecte = ok);
      if (ok) await c.track({'nom': moi, 'id': monId, 'cle': maCle, 't': arrivee});
    });
  }

  void envoyerRep(int m, int a, int g) => canal?.sendBroadcastMessage(event: 'rep', payload: {'m': m, 'cle': maCle, 'a': a, 'g': g});

  void renvoyer() {
    reps.forEach((m, v) {
      final r = v[maCle];
      if (r != null) envoyerRep(m, r[0], r[1]);
    });
  }

  void recevoir(Map<String, dynamic> x) {
    if (x['m'] is! num || x['a'] is! num || x['g'] is! num) return;
    final k = '${x['cle']}';
    if (k == maCle) return;
    reps.putIfAbsent((x['m'] as num).toInt(), () => {})[k] = [(x['a'] as num).toInt(), (x['g'] as num).toInt()];
    if (!mounted) return;
    setState(() {});
    verifier();
  }

  // ── Déroulement ──

  void demarrer() {
    setState(() {
      phase = 'compte';
      compte = 3;
    });
    tmCompte = Timer.periodic(const Duration(seconds: 1), (tm) {
      if (!mounted) {
        tm.cancel();
        return;
      }
      setState(() => compte--);
      if (compte <= 0) {
        tm.cancel();
        setState(() => phase = 'jeu');
        verifier();
      }
    });
  }

  String get cleAutre => '${partenaire?['cle']}';
  String get nomAutre => '${partenaire?['nom'] ?? '?'}';

  void verifier() {
    if (phase != 'jeu' || revele || manche >= nb || partenaire == null) return;
    final r = reps[manche];
    if (r != null && r[maCle] != null && r[cleAutre] != null) {
      setState(() => revele = true);
      tmRevele?.cancel();
      tmRevele = Timer(const Duration(milliseconds: 3800), avancer);
    }
  }

  void avancer() {
    if (!mounted) return;
    setState(() {
      revele = false;
      manche++;
      choixA = null;
    });
    if (manche >= nb) {
      terminer();
    } else {
      verifier();
    }
  }

  int pts(int m) {
    final r = reps[m];
    if (r == null || partenaire == null) return 0;
    final u = r[maCle], v = r[cleAutre];
    if (u == null || v == null) return 0;
    return (u[1] == v[0] ? 1 : 0) + (v[1] == u[0] ? 1 : 0) + (u[0] == v[0] ? 1 : 0);
  }

  int get total {
    var s = 0;
    for (var m = 0; m < nb; m++) {
      s += pts(m);
    }
    return s;
  }

  void deviner(int g) {
    final a = choixA;
    if (a == null) return;
    reps.putIfAbsent(manche, () => {})[maCle] = [a, g];
    envoyerRep(manche, a, g);
    setState(() {});
    verifier();
  }

  Future<void> terminer() async {
    setState(() => phase = 'fin');
    final pct = (total * 100 / (nb * 3)).round();
    final idAutre = '${partenaire?['id'] ?? ''}';
    final ids = [monId, idAutre];
    final noms = [moi, nomAutre]..sort();
    final cle = ids.every((e) => e.isNotEmpty) ? ([...ids]..sort()).join('|') : noms.join('|');
    if (chef) {
      try {
        await base.from('fs_duo_scores').insert({'type': widget.type, 'duo_key': cle, 'nom_a': moi, 'nom_b': nomAutre, 'score': total, 'pct': pct});
      } catch (_) {
        erreurSauve = t('Score non enregistré : vérifie la connexion.', 'Score not saved: check your connection.');
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 1800));
    }
    try {
      final l = await _classement(widget.type);
      final i = l.indexWhere((d) => d.cle == cle);
      if (mounted) {
        setState(() {
          leader = l.isEmpty ? null : l.first;
          monDuo = i < 0 ? null : l[i];
          rang = i < 0 ? null : i + 1;
          classementPret = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => classementPret = true);
    }
  }

  // ── Interface ──

  Widget carteQuestion(String etiquette, String texte, Color col) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [surface, Color.lerp(surface, col, 0.14)!]),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: col.withOpacity(0.55), width: 2),
          boxShadow: [BoxShadow(color: col.withOpacity(0.25), blurRadius: 18)]),
      child: Column(children: [
        Text(etiquette, style: _w(11, color: col, espace: 3)),
        const SizedBox(height: 8),
        Text(texte, textAlign: TextAlign.center, style: _w(22, color: clair)),
      ]));

  Widget choix(String lettre, String texte, List<Color> cols, VoidCallback onTap, int delai) => Apparait(
      GestureDetector(
          onTap: onTap,
          child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
              decoration: BoxDecoration(gradient: LinearGradient(colors: cols), borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: cols[0].withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 5))]),
              child: Row(children: [
                Container(width: 36, height: 36, alignment: Alignment.center, decoration: BoxDecoration(color: Colors.white.withOpacity(0.22), shape: BoxShape.circle), child: Text(lettre, style: _w(17))),
                const SizedBox(width: 14),
                Expanded(child: Text(texte, style: _w(18))),
              ]))),
      delai: delai);

  Widget entete() => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(children: [
        Row(children: [
          Text('${t('Manche', 'Round')} ${min(manche + 1, nb)}/$nb', style: _w(14, color: clair)),
          const Spacer(),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(gradient: LinearGradient(colors: _couleurs(widget.type)), borderRadius: BorderRadius.circular(14)),
              child: Text('$total pts', style: _w(14))),
        ]),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: manche / nb),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: v, minHeight: 8, backgroundColor: _violet.withOpacity(0.12), color: _couleurs(widget.type)[0]))),
        if (presents.length < 2) Padding(padding: const EdgeInsets.only(top: 8), child: Text(t('$nomAutre s’est déconnecté…', '$nomAutre disconnected…'), style: _w(12, color: _rose))),
      ]));

  Widget vueAttente() => Center(
      key: const ValueKey('attente'),
      child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedBuilder(animation: pulse, builder: (_, __) => Transform.scale(scale: 1 + 0.12 * pulse.value, child: Icon(couple ? Icons.favorite_rounded : Icons.handshake_rounded, size: 76, color: Colors.white))),
            const SizedBox(height: 18),
            Text(t('En attente de ton partenaire…', 'Waiting for your partner…'), style: _w(20, color: clair), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(t('Envoie-lui ce code, il le saisit dans « Rejoindre ».', 'Send them this code, they enter it in “Join”.'), style: TextStyle(color: doux), textAlign: TextAlign.center),
            const SizedBox(height: 18),
            GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: widget.code));
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('Code copié', 'Code copied'))));
                },
                child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                    decoration: BoxDecoration(gradient: LinearGradient(colors: _couleurs(widget.type)), borderRadius: BorderRadius.circular(24)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(widget.code, style: _w(36, espace: 10)),
                      const SizedBox(width: 12),
                      const Icon(Icons.copy_rounded, color: Colors.white70),
                    ]))),
            const SizedBox(height: 16),
            Text(connecte ? t('Connecté', 'Connected') : t('Connexion…', 'Connecting…'), style: TextStyle(color: connecte ? const Color(0xFF14B86A) : doux, fontWeight: FontWeight.w700)),
          ])));

  Widget vueCompte() => Center(
      key: const ValueKey('compte'),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t('Prêts ?', 'Ready?'), style: _w(22, color: doux)),
        const SizedBox(height: 10),
        TweenAnimationBuilder<double>(
            key: ValueKey(compte),
            tween: Tween(begin: 2.2, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (_, v, __) => Transform.scale(scale: v, child: Text(compte > 0 ? '$compte' : 'GO', style: _w(110, color: _couleurs(widget.type)[0], poids: FontWeight.w900)))),
        Text('$moi & $nomAutre', style: _w(16, color: clair)),
      ]));

  Widget vueJeu() {
    final q = qs[min(manche, nb - 1)];
    Widget corps;
    final mien = reps[manche]?[maCle];
    if (revele) {
      corps = vueReveil(q);
    } else if (mien != null) {
      corps = Column(children: [
        carteQuestion(t('QUESTION', 'QUESTION'), q.q, _violet),
        const SizedBox(height: 40),
        AnimatedBuilder(animation: pulse, builder: (_, __) => Opacity(opacity: 0.5 + 0.5 * pulse.value, child: Text(t('$nomAutre réfléchit…', '$nomAutre is thinking…'), style: _w(17, color: doux, poids: FontWeight.w700)))),
      ]);
    } else if (choixA == null) {
      corps = Column(key: ValueKey('a$manche'), children: [
        carteQuestion(t('TOI D’ABORD', 'YOU FIRST'), q.q, _couleurs(widget.type)[0]),
        choix('A', q.opt(0), const [Color(0xFF3B82F6), _violet], () => setState(() => choixA = 0), 80),
        choix('B', q.opt(1), const [_orange, _rose], () => setState(() => choixA = 1), 160),
      ]);
    } else {
      corps = Column(key: ValueKey('g$manche'), children: [
        carteQuestion(t('DEVINE', 'GUESS'), t('Que va choisir $nomAutre ?', 'What will $nomAutre pick?'), _violet),
        choix('A', q.opt(0), const [Color(0xFF3B82F6), _violet], () => deviner(0), 80),
        choix('B', q.opt(1), const [_orange, _rose], () => deviner(1), 160),
      ]);
    }
    return Column(key: const ValueKey('jeu'), children: [
      entete(),
      Expanded(child: SingleChildScrollView(child: AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: corps))),
    ]);
  }

  Widget ligneReveil(String nom, List<int> r, List<int> autre, _Q q) {
    final juste = r[1] == autre[0];
    return Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: (juste ? const Color(0xFF14B86A) : _rose).withOpacity(0.5), width: 1.5)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(nom, style: _w(13, color: accent, espace: 1)),
          const SizedBox(height: 4),
          Text('${t('Choix', 'Pick')} : ${q.opt(r[0])}', style: _w(16, color: clair)),
          const SizedBox(height: 2),
          Text('${juste ? 'Bravo' : 'Raté'} · ${t('Pensait que l’autre prendrait', 'Thought the other would pick')} : ${q.opt(r[1])}', style: TextStyle(color: doux, fontSize: 13)),
        ]));
  }

  Widget vueReveil(_Q q) {
    final r = reps[manche]!;
    final u = r[maCle]!, v = r[cleAutre]!;
    final p = pts(manche);
    final msg = p == 3
        ? t('Synchro parfaite !', 'Perfect sync!')
        : (p == 0 ? t('Vous ne vous connaissez pas encore', 'You do not know each other yet') : t('Pas mal du tout !', 'Not bad at all!'));
    return Column(key: ValueKey('r$manche'), children: [
      carteQuestion(t('RÉSULTAT', 'RESULT'), q.q, p == 0 ? _rose : const Color(0xFF14B86A)),
      ligneReveil(moi, u, v, q),
      ligneReveil(nomAutre, v, u, q),
      const SizedBox(height: 16),
      TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.3, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (_, s, __) => Transform.scale(
              scale: s,
              child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(gradient: LinearGradient(colors: _couleurs(widget.type)), borderRadius: BorderRadius.circular(22)),
                  child: Text('+$p', style: _w(34))))),
      const SizedBox(height: 8),
      Text(msg, textAlign: TextAlign.center, style: _w(16, color: clair)),
    ]);
  }

  Widget vueFin() {
    final pct = (total * 100 / (nb * 3)).round();
    final cols = _couleurs(widget.type);
    final premier = rang == 1;
    String titre;
    if (!classementPret) {
      titre = t('Calcul du classement…', 'Computing the ranking…');
    } else if (premier) {
      titre = couple ? t('Vous êtes le meilleur couple de FUN·SPACE !', 'You are the best couple on FUN·SPACE!') : t('Vous êtes les meilleurs amis de FUN·SPACE !', 'You are the best friends on FUN·SPACE!');
    } else if (rang != null && leader != null) {
      titre = t('Vous êtes n°$rang. Le n°1 : ${leader!.a} & ${leader!.b}. Dépassez-les !', 'You are #$rang. #1: ${leader!.a} & ${leader!.b}. Beat them!');
    } else {
      titre = t('Bien joué !', 'Well played!');
    }
    return Stack(key: const ValueKey('fin'), children: [
      if (premier) const Positioned.fill(child: IgnorePointer(child: _Confettis())),
      Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('$moi & $nomAutre', style: _w(18, color: clair)),
                const SizedBox(height: 16),
                TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: pct.toDouble()),
                    duration: const Duration(milliseconds: 1600),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => SizedBox(
                        width: 190,
                        height: 190,
                        child: Stack(alignment: Alignment.center, children: [
                          SizedBox.expand(child: CircularProgressIndicator(value: v / 100, strokeWidth: 14, backgroundColor: _violet.withOpacity(0.12), color: cols[0])),
                          Column(mainAxisSize: MainAxisSize.min, children: [
                            Text('${v.round()} %', style: _w(46, color: clair, poids: FontWeight.w900)),
                            Text('$total / ${nb * 3}', style: TextStyle(color: doux, fontWeight: FontWeight.w700)),
                          ]),
                        ]))),
                const SizedBox(height: 20),
                Text(titre, textAlign: TextAlign.center, style: _w(19, color: clair)),
                if (monDuo != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(t('Note du duo : ${monDuo!.note}', 'Duo rating: ${monDuo!.note}'), style: TextStyle(color: doux, fontWeight: FontWeight.w700))),
                if (erreurSauve != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(erreurSauve!, textAlign: TextAlign.center, style: const TextStyle(color: _rose))),
                if (!classementPret) const Padding(padding: EdgeInsets.only(top: 12), child: CircularProgressIndicator()),
                const SizedBox(height: 22),
                _Bouton(t('Voir le classement', 'See the ranking'), cols, Icons.emoji_events_rounded, () => Navigator.of(context).pop()),
              ]))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    Widget corps;
    if (pleine) {
      corps = Center(key: const ValueKey('pleine'), child: Padding(padding: const EdgeInsets.all(24), child: Text(t('Cette salle a déjà deux joueurs.', 'This room already has two players.'), textAlign: TextAlign.center, style: _w(18, color: clair))));
    } else if (phase == 'attente') {
      corps = vueAttente();
    } else if (phase == 'compte') {
      corps = vueCompte();
    } else if (phase == 'jeu') {
      corps = vueJeu();
    } else {
      corps = vueFin();
    }
    return Scaffold(
        appBar: AppBar(title: Text('Synchro · ${widget.code}'), backgroundColor: Colors.transparent),
        body: DecoratedBox(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [fond, Color.lerp(fond, _violet, 0.1)!])),
            child: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), child: AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: corps)))));
  }
}

// ─────────────────────────── Confettis ───────────────────────────

class _Confettis extends StatefulWidget {
  const _Confettis();
  @override
  State<_Confettis> createState() => _ConfettisEtat();
}

class _ConfettisEtat extends State<_Confettis> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
  static const _e = [Icons.celebration_rounded, Icons.star_rounded, Icons.emoji_events_rounded, Icons.auto_awesome_rounded, Icons.favorite_rounded, Icons.cake_rounded];

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (_, bc) => AnimatedBuilder(
          animation: c,
          builder: (_, __) => Stack(children: [
                for (var i = 0; i < 24; i++)
                  Positioned(
                      left: ((i * 0.173) % 1.0) * (bc.maxWidth - 30) + sin(c.value * 2 * pi + i) * 12,
                      top: -30 + ((c.value * (0.6 + (i % 4) * 0.2) + i * 0.083) % 1.0) * (bc.maxHeight + 40),
                      child: Transform.rotate(angle: c.value * 2 * pi + i, child: Icon(_e[i % _e.length], size: 18.0 + (i % 3) * 6, color: [const Color(0xFF7B2FFF), const Color(0xFFE11D72), const Color(0xFF22D3EE), const Color(0xFFFFB020)][i % 4]))),
              ])));
}
