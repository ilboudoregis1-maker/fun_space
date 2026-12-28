import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'commun.dart';

typedef _D = Map<String, dynamic>;

final versPublic = ValueNotifier<int>(0);
final majWow = ValueNotifier<int>(0);

class PageWow extends StatefulWidget {
  final bool resume;
  const PageWow({super.key, this.resume = false});
  @override
  State<PageWow> createState() => _PageWowState();
}

class _PageWowState extends State<PageWow> with AutomaticKeepAliveClientMixin {
  List<_D>? defis;
  bool erreur = false, envoi = false;
  final _c = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    majWow.addListener(_maj);
    _maj();
  }

  @override
  void dispose() {
    majWow.removeListener(_maj);
    _c.dispose();
    super.dispose();
  }

  Future<void> _maj() async {
    try {
      final r = await base.rpc('defis_publics');
      final l = <_D>[];
      for (final x in (r as List)) {
        final d = Map<String, dynamic>.from(x as Map);
        d['reponses'] = [for (final y in (d['reponses'] as List? ?? const [])) Map<String, dynamic>.from(y as Map)];
        l.add(d);
      }
      if (mounted) {
        setState(() {
          defis = l;
          erreur = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => erreur = true);
    }
  }

  _D? get courant {
    for (final d in defis ?? <_D>[]) {
      if (d['statut'] == 'publie') return d;
    }
    return null;
  }

  Future<void> _repondre(_D d) async {
    setState(() => envoi = true);
    try {
      await base.rpc('defi_repondre', params: {'p_defi': d['id'], 'p_texte': _c.text});
      _c.clear();
      message(t('Merci ! Ta réponse sera publiée après validation.', 'Thanks! Your answer will be published after review.'));
      await _maj();
    } catch (e) {
      message('Erreur : $e');
    }
    if (mounted) setState(() => envoi = false);
  }

  Future<void> _wow(_D r) async {
    HapticFeedback.lightImpact();
    final avant = r['moi_wow'] == true;
    final n = ((r['wow'] as num?) ?? 0).toInt();
    setState(() {
      r['moi_wow'] = !avant;
      r['wow'] = n + (avant ? -1 : 1);
    });
    try {
      await base.rpc('defi_wow', params: {'p_rep': r['id']});
    } catch (_) {
      if (mounted) {
        setState(() {
          r['moi_wow'] = avant;
          r['wow'] = n;
        });
      }
    }
  }

  Widget _etat(IconData i, String s) => Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Icon(i, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(s, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600))),
      ]));

  Widget _carteQuestion(_D d) {
    final ma = d['ma_reponse'] is Map ? Map<String, dynamic>.from(d['ma_reponse'] as Map) : null;
    final statut = ma?['statut'];
    return Apparait(Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(20),
        decoration: neon(const Color(0xFF7B2FFF)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(t('QUESTION DU JOUR', 'QUESTION OF THE DAY'), style: st(12).copyWith(letterSpacing: 2)),
          ]),
          const SizedBox(height: 12),
          Text('${d['texte']}', style: st(23).copyWith(height: 1.25)),
          const SizedBox(height: 16),
          if (statut == 'attente')
            _etat(Icons.hourglass_top_rounded, t('Ta réponse attend la validation de l’équipe.', 'Your answer is waiting for review.'))
          else if (statut == 'approuve')
            _etat(Icons.check_circle_rounded, t('Ta réponse est publiée, sans ton nom.', 'Your answer is published, without your name.'))
          else ...[
            if (statut == 'refuse') _etat(Icons.info_rounded, t('Ta réponse n’a pas été retenue. Tu peux la reformuler.', 'Your answer was not accepted. You can rephrase it.')),
            const SizedBox(height: 8),
            TextField(
                controller: _c,
                maxLength: 500,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                    hintText: t('Ta réponse, en toute liberté…', 'Your answer, freely…'),
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.16),
                    counterStyle: const TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none))),
            const SizedBox(height: 6),
            SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF7B2FFF), padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: envoi ? null : () => _repondre(d),
                    icon: const Icon(Icons.theater_comedy_rounded),
                    label: Text(envoi ? '…' : t('Répondre anonymement', 'Answer anonymously')))),
            const SizedBox(height: 8),
            Text(t('Publiée sans ton nom après validation. L’équipe voit qui écrit, uniquement pour modérer.', 'Published without your name after review. The team sees who writes, only to moderate.'),
                style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
          ],
        ])));
  }

  Widget _reponse(_D r, int i) {
    final id = (r['id'] as num?)?.toInt() ?? 0;
    final moi = r['moi_wow'] == true;
    final n = ((r['wow'] as num?) ?? 0).toInt();
    final c = Color.lerp(const Color(0xFF7B2FFF), const Color(0xFFF0309A), (id % 10) / 10)!;
    return Apparait(
        delai: (i < 6 ? i : 6) * 60,
        Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: verre(c),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [c, Color.lerp(c, orange, 0.6)!])),
                  child: const Icon(Icons.theater_comedy_rounded, color: Colors.white, size: 20)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Anonyme', 'Anonymous'), style: TextStyle(color: doux, fontSize: 11.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('${r['texte']}', style: TextStyle(color: clair, fontSize: 15.5, height: 1.35)),
              ])),
              const SizedBox(width: 8),
              GestureDetector(
                  onTap: () => _wow(r),
                  child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: moi ? ambre.withOpacity(0.2) : Colors.transparent, borderRadius: BorderRadius.circular(14), border: Border.all(color: moi ? ambre : doux.withOpacity(0.35))),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        AnimatedScale(scale: moi ? 1.2 : 1, duration: const Duration(milliseconds: 180), child: const Text('🤩', style: TextStyle(fontSize: 20))),
                        Text('$n', style: TextStyle(color: moi ? dore : doux, fontSize: 12, fontWeight: FontWeight.w800)),
                      ]))),
            ])));
  }

  Widget _en(String s) => Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 10), child: Text(s, style: TextStyle(color: clair, fontSize: 17, fontWeight: FontWeight.w800)));

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final cur = courant;
    final anciens = [for (final d in defis ?? <_D>[]) if (d != cur) d];
    if (widget.resume) {
      if (defis == null) return const SizedBox.shrink();
      final reps = cur == null ? const [] : cur['reponses'] as List;
      return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (cur != null) _carteQuestion(cur),
            for (var i = 0; i < reps.length && i < 3; i++) _reponse(reps[i] as _D, i),
            TextButton.icon(
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(appBar: AppBar(title: const Text('Waouh')), body: const PageWow())));
                  _maj();
                },
                icon: const Icon(Icons.auto_awesome_rounded),
                label: Text(t('Toutes les réponses et questions', 'All answers and questions'))),
          ]));
    }
    return RefreshIndicator(
        onRefresh: _maj,
        child: ListView(padding: const EdgeInsets.fromLTRB(14, 8, 14, 100), children: [
          if (erreur)
            Padding(padding: const EdgeInsets.only(top: 80), child: Center(child: Text(t('Chargement impossible', 'Could not load'), style: TextStyle(color: doux))))
          else if (defis == null)
            const Padding(padding: EdgeInsets.only(top: 80), child: Center(child: CircularProgressIndicator()))
          else ...[
            if (cur == null)
              Padding(
                  padding: const EdgeInsets.only(top: 60, bottom: 30),
                  child: Center(
                      child: Column(children: [
                    Flotte(const Icon(Icons.auto_awesome_rounded, size: 64, color: Color(0xFF7B2FFF))),
                    const SizedBox(height: 12),
                    Text(t('La prochaine question arrive bientôt', 'The next question is coming soon'), style: TextStyle(color: doux)),
                  ]))),
            if (cur != null) ...[
              _carteQuestion(cur),
              _en(t('Ce que dit la communauté', 'What the community says')),
              if ((cur['reponses'] as List).isEmpty) Padding(padding: const EdgeInsets.only(bottom: 20), child: Text(t('Sois le premier à répondre !', 'Be the first to answer!'), style: TextStyle(color: doux))),
              for (var i = 0; i < (cur['reponses'] as List).length; i++) _reponse((cur['reponses'] as List)[i] as _D, i),
            ],
            if (anciens.isNotEmpty) ...[
              const SizedBox(height: 10),
              _en(t('Questions précédentes', 'Previous questions')),
              for (final d in anciens)
                Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: verre(),
                    child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                            title: Text('${d['texte']}', style: TextStyle(color: clair, fontWeight: FontWeight.w800)),
                            subtitle: Text('${(d['reponses'] as List).length} ${t('réponses', 'answers')}', style: TextStyle(color: doux, fontSize: 12)),
                            childrenPadding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                            children: [for (var i = 0; i < (d['reponses'] as List).length; i++) _reponse((d['reponses'] as List)[i] as _D, i)]))),
            ],
          ],
        ]));
  }
}

class QuestionAccueil extends StatefulWidget {
  final VoidCallback ouvrir;
  const QuestionAccueil(this.ouvrir, {super.key});
  @override
  State<QuestionAccueil> createState() => _QuestionAccueil();
}

class _QuestionAccueil extends State<QuestionAccueil> {
  String? question;

  @override
  void initState() {
    super.initState();
    majWow.addListener(_charger);
    _charger();
  }

  @override
  void dispose() {
    majWow.removeListener(_charger);
    super.dispose();
  }

  Future<void> _charger() async {
    try {
      final r = await base.rpc('defis_publics') as List;
      for (final x in r) {
        final d = x as Map;
        if (d['statut'] == 'publie') {
          if (mounted) setState(() => question = '${d['texte']}');
          return;
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
      onTap: widget.ouvrir,
      child: Container(
          padding: const EdgeInsets.all(16),
          decoration: verre(const Color(0xFF7B2FFF)),
          child: Row(children: [
            const Icon(Icons.theater_comedy_rounded, color: Color(0xFF7B2FFF), size: 30),
            const SizedBox(width: 12),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('Question du jour · réponse anonyme', 'Question of the day · anonymous'), style: TextStyle(color: doux, fontSize: 12)),
              Text(question ?? t('Voir la question dans Social', 'See the question in Social'), style: st(15, clair)),
            ])),
            Icon(Icons.chevron_right_rounded, color: doux),
          ])));
}
