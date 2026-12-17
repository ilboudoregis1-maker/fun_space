import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'commun.dart';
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
  int onglet = 0;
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

  Widget composer() => Container(
      padding: const EdgeInsets.all(16),
      decoration: neon(violet),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t('Pose une question ou partage une pensée', 'Ask a question or share a thought'), style: st(17)),
        const SizedBox(height: 10),
        TextField(
            controller: saisie,
            minLines: 2,
            maxLines: 4,
            maxLength: 300,
            style: const TextStyle(color: Color(0xFF1B1430)),
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
                hintText: t('Ex. : Que penses-tu vraiment de moi ?', 'e.g. What do you really think of me?'),
                hintStyle: const TextStyle(color: Color(0xFF777093)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)))),
        SizedBox(
            height: 40,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final e in questions.keys)
                Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                        label: Text('🎲 ${l(e)}'),
                        onPressed: () {
                          final liste = [...questions[e]!]..shuffle();
                          saisie.text = l(liste.first);
                        })),
            ])),
        const SizedBox(height: 10),
        FilledButton.icon(
            onPressed: envoi ? null : creer,
            icon: const Icon(Icons.ios_share_rounded),
            label: Text(t('Créer mon lien et partager', 'Create my link and share'))),
      ]));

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
    Widget vide(String s) => Padding(padding: const EdgeInsets.all(30), child: Text(s, textAlign: TextAlign.center, style: TextStyle(color: doux)));
    return Scaffold(
        appBar: AppBar(title: const Text('Questions'), actions: [IconButton(onPressed: charger, icon: const Icon(Icons.refresh_rounded))]),
        body: RefreshIndicator(
            onRefresh: charger,
            child: ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(16), children: [
              composer(),
              const SizedBox(height: 16),
              SegmentedButton<int>(
                  segments: [
                    ButtonSegment(value: 0, label: Text('${t('Réponses', 'Replies')} (${reponses.length})')),
                    ButtonSegment(value: 1, label: Text('${t('Mes questions', 'My questions')} (${mes.length})')),
                  ],
                  selected: {onglet},
                  onSelectionChanged: (s) => setState(() => onglet = s.first)),
              const SizedBox(height: 16),
              if (attente) const Center(child: CircularProgressIndicator()),
              if (erreur.isNotEmpty) vide(erreur),
              if (!attente && onglet == 0) ...[
                if (reponses.isEmpty) vide(t('Pas encore de réponse. Partage ton lien !', 'No reply yet. Share your link!')),
                for (final (q, r) in reponses) carteReponse(q, r),
              ],
              if (!attente && onglet == 1) ...[
                if (mes.isEmpty) vide(t('Aucune question pour le moment.', 'No question yet.')),
                for (final q in mes) carteQuestion(q),
              ],
            ])));
  }
}
