import 'sons.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'commun.dart';
import 'compte.dart';
import 'contenu.dart';
import 'gages.dart';

// Adresse de la page web de réponse, fournie à la compilation (--dart-define=LIEN=...)
const _lien = String.fromEnvironment('LIEN');

class PageQuestions extends StatefulWidget {
  const PageQuestions({super.key});
  @override
  State<PageQuestions> createState() => _Q();
}

class _Q extends State<PageQuestions> {
  final saisie = TextEditingController();
  List<Map<String, dynamic>> mes = [];
  final nouvelles = <String>{};
  bool attente = true, envoi = false;
  String erreur = '';
  Timer? minuteur;

  @override
  void initState() {
    super.initState();
    charger();
    minuteur = Timer.periodic(const Duration(seconds: 20), (_) => charger());
  }

  @override
  void dispose() {
    minuteur?.cancel();
    saisie.dispose();
    super.dispose();
  }

  Future<void> charger() async {
    try {
      final r = await base.from('ano_questions').select('*, ano_reponses(*)').order('created_at', ascending: false);
      final liste = [for (final m in r) Map<String, dynamic>.from(m)];
      final nonLues = <String>[
        for (final q in liste)
          for (final x in q['ano_reponses'] as List)
            if (x['lue'] == false) x['id'] as String
      ];
      if (!mounted) return;
      setState(() {
        mes = liste;
        nouvelles.addAll(nonLues);
        attente = false;
        erreur = '';
      });
      if (nonLues.isNotEmpty) await base.from('ano_reponses').update({'lue': true}).inFilter('id', nonLues);
    } catch (_) {
      if (mounted) {
        setState(() {
          attente = false;
          erreur = t('Impossible de charger. Vérifie internet et la base (funspace-maj.sql).', 'Cannot load. Check your internet and the database.');
        });
      }
    }
  }

  String adresseDe(String code) => '$_lien?q=$code';

  Future<void> partager(String texte, String code) async {
    if (_lien.isEmpty) {
      message(t('Lien non configuré dans cette version', 'Link not set in this build'));
      return;
    }
    await essayer(() async {
      await SharePlus.instance.share(ShareParams(text: '$texte\n\n${t('Réponds-moi anonymement', 'Answer me anonymously')} 🤫\n${adresseDe(code)}'));
    });
  }

  Future<void> creer() async {
    final texte = saisie.text.trim();
    if (texte.isEmpty || envoi) return;
    setState(() => envoi = true);
    try {
      final r = await base.from('ano_questions').insert({'texte': couper(texte, 300)}).select('code').single();
      saisie.clear();
      gagner(5);
      jouerSon('bonus');
      await charger();
      await partager(texte, r['code'] as String);
    } catch (e) {
      message(t('Envoi impossible : $e', 'Could not send: $e'));
    }
    if (mounted) setState(() => envoi = false);
  }

  void confirmer(String titreDialogue, Future<void> Function() action) => showDialog(
      context: context,
      builder: (d) => AlertDialog(title: Text(titreDialogue), actions: [
            TextButton(onPressed: () => Navigator.pop(d), child: Text(t('Annuler', 'Cancel'))),
            FilledButton(
                onPressed: () async {
                  Navigator.pop(d);
                  await essayer(action);
                  await charger();
                },
                child: Text(t('Supprimer', 'Delete'))),
          ]));

  void hasard() {
    final liste = [for (final groupe in questions.values) ...groupe]..shuffle();
    saisie.text = l(liste.first);
  }

  Widget composer() => ListView(padding: const EdgeInsets.all(20), children: [
        Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7B2FFF), Color(0xFFF0309A), Color(0xFFFF8A1F)]),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [BoxShadow(color: rose.withOpacity(0.4), blurRadius: 28, offset: const Offset(0, 12))]),
            child: Column(children: [
              avatar(pseudo.value, 34),
              const SizedBox(height: 8),
              Text('@${pseudo.value}', style: st(14)),
              const SizedBox(height: 14),
              Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: TextField(
                      controller: saisie,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: 300,
                      textAlign: TextAlign.center,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(color: Color(0xFF1B1430), fontSize: 20, fontWeight: FontWeight.w800),
                      decoration: InputDecoration(hintText: t('Pose une question ou partage une pensée…', 'Ask a question or share a thought…'), hintStyle: const TextStyle(color: Color(0xFF9C95B5)), border: InputBorder.none))),
              const SizedBox(height: 12),
              TextButton.icon(onPressed: hasard, icon: const Icon(Icons.casino_rounded, color: Colors.white), label: Text(t('Une idée au hasard', 'Random idea'), style: st(13))),
            ])),
        const SizedBox(height: 18),
        FilledButton.icon(
            style: FilledButton.styleFrom(padding: const EdgeInsets.all(18)),
            onPressed: envoi ? null : creer,
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(t('Créer mon lien et partager', 'Create my link and share'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
        const SizedBox(height: 12),
        Text(t('Ceux qui ouvrent le lien répondent sans nom et sans compte.', 'People with the link reply without name or account.'), textAlign: TextAlign.center, style: TextStyle(color: doux)),
      ]);

  Widget carteReponse(Map<String, dynamic> q, Map<String, dynamic> r) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Apparait(Container(
          decoration: verre(rose),
          clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF6A2CFF), rose])),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(t('RÉPONSE ANONYME 🤫', 'ANONYMOUS REPLY 🤫'), style: st(11).copyWith(letterSpacing: 2))),
                    if (nouvelles.contains(r['id'])) Text(t('NOUVEAU', 'NEW'), style: st(11, ambre)),
                  ]),
                  const SizedBox(height: 8),
                  Text('${q['texte']}', style: st(15)),
                ])),
            Padding(padding: const EdgeInsets.all(18), child: Text('${r['texte']}', textAlign: TextAlign.center, style: st(19, clair))),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              TextButton.icon(
                  onPressed: () => essayer(() async {
                        await SharePlus.instance.share(ShareParams(text: '${q['texte']}\n→ ${r['texte']}\n\nFUN-SPACE'));
                      }),
                  icon: const Icon(Icons.ios_share_rounded, size: 18),
                  label: Text(t('Partager', 'Share'))),
              TextButton.icon(
                  onPressed: () {
                    publier('${q['texte']} → ${r['texte']}');
                    message(t('Publié', 'Posted'));
                  },
                  icon: const Icon(Icons.forum_rounded, size: 18),
                  label: Text(t('Publier', 'Post'))),
              IconButton(
                  tooltip: t('Supprimer', 'Delete'),
                  icon: const Icon(Icons.delete_outline_rounded, color: rose),
                  onPressed: () => confirmer(t('Supprimer cette réponse ?', 'Delete this reply?'), () async {
                        await base.from('ano_reponses').delete().eq('id', r['id']);
                      })),
            ]),
          ]))));

  Widget carteQuestion(Map<String, dynamic> q) {
    final code = q['code'] as String;
    final actif = q['actif'] == true;
    return boite(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('${q['texte']}', style: st(16, clair)),
      const SizedBox(height: 6),
      Text('${(q['ano_reponses'] as List).length} ${t('réponse(s)', 'reply(ies)')}  ·  ${actif ? t('ouverte', 'open') : t('fermée', 'closed')}', style: TextStyle(color: doux)),
      Row(children: [
        IconButton(tooltip: t('Partager', 'Share'), icon: Icon(Icons.ios_share_rounded, color: accent), onPressed: actif ? () => partager('${q['texte']}', code) : null),
        IconButton(
            tooltip: t('Copier le lien', 'Copy link'),
            icon: Icon(Icons.link_rounded, color: accent),
            onPressed: actif && _lien.isNotEmpty
                ? () {
                    Clipboard.setData(ClipboardData(text: adresseDe(code)));
                    message(t('Lien copié', 'Link copied'));
                  }
                : null),
        const Spacer(),
        Switch(
            value: actif,
            onChanged: (v) async {
              await essayer(() async {
                await base.from('ano_questions').update({'actif': v}).eq('code', code);
              });
              await charger();
            }),
        IconButton(
            tooltip: t('Supprimer', 'Delete'),
            icon: const Icon(Icons.delete_outline_rounded, color: rose),
            onPressed: () => confirmer(t('Supprimer la question et ses réponses ?', 'Delete the question and its replies?'), () async {
                  await base.from('ano_questions').delete().eq('code', code);
                })),
      ]),
    ]), violet);
  }

  @override
  Widget build(BuildContext context) {
    final reponses = <(Map<String, dynamic>, Map<String, dynamic>)>[
      for (final q in mes)
        for (final r in q['ano_reponses'] as List) (q, Map<String, dynamic>.from(r as Map))
    ]..sort((a, b) => '${b.$2['created_at']}'.compareTo('${a.$2['created_at']}'));
    Widget vide(IconData ic, String s) => Padding(
        padding: const EdgeInsets.all(40),
        child: Column(children: [Flotte(Icon(ic, size: 70, color: accent)), const SizedBox(height: 14), Text(s, textAlign: TextAlign.center, style: TextStyle(color: doux))]));
    Widget liste(List<Widget> enfants) => RefreshIndicator(
        onRefresh: charger,
        child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(16), children: [
          if (attente) const Center(child: CircularProgressIndicator()),
          if (erreur.isNotEmpty) vide(Icons.cloud_off_rounded, erreur),
          if (!attente && erreur.isEmpty) ...enfants,
        ]));
    return DefaultTabController(
        length: 3,
        child: Scaffold(
            appBar: AppBar(
                title: const Text('Questions'),
                actions: [IconButton(onPressed: charger, icon: const Icon(Icons.refresh_rounded))],
                bottom: TabBar(tabs: [
                  Tab(icon: const Icon(Icons.add_circle_rounded), text: t('Créer', 'Create')),
                  Tab(icon: Badge(isLabelVisible: nouvelles.isNotEmpty, label: Text('${nouvelles.length}'), child: const Icon(Icons.mark_email_unread_rounded)), text: '${t('Réponses', 'Replies')} ${reponses.length}'),
                  Tab(icon: const Icon(Icons.link_rounded), text: '${t('Mes liens', 'My links')} ${mes.length}'),
                ])),
            body: TabBarView(children: [
              composer(),
              liste([
                if (reponses.isEmpty) vide(Icons.inbox_rounded, t('Pas encore de réponse. Partage ton lien !', 'No reply yet. Share your link!')),
                for (final (q, r) in reponses) carteReponse(q, r),
              ]),
              liste([
                if (mes.isEmpty) vide(Icons.link_off_rounded, t('Aucun lien pour le moment.', 'No link yet.')),
                for (final q in mes) carteQuestion(q),
              ]),
            ])));
  }
}
