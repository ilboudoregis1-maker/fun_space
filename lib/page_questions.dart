import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'langue.dart';
import 'theme.dart';
import 'widgets.dart';
import 'donnees.dart';

class PageQuestions extends StatefulWidget {
  const PageQuestions({super.key});
  @override
  State<PageQuestions> createState() => _PageQuestionsState();
}

class _PageQuestionsState extends State<PageQuestions> {
  final _c = TextEditingController();
  final _r = math.Random();
  bool _recues = true;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _envoyer() {
    final txt = _c.text.trim();
    if (txt.isEmpty) return;
    Donnees.envoyees.insert(0, txt);
    _c.clear();
    FocusScope.of(context).unfocus();
    Donnees.maj.value++;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(t('Question envoyée en anonyme ✨', 'Question sent anonymously ✨')),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Neon.violet,
    ));
  }

  void _repondre(Recue q) {
    final rc = TextEditingController(text: q.r);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Neon.carte,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr(q.q),
                style: const TextStyle(
                    color: Neon.texte, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            TextField(
              controller: rc,
              minLines: 2,
              maxLines: 4,
              style: const TextStyle(color: Neon.texte),
              decoration: champ(t('Ta réponse...', 'Your answer...')),
            ),
            const SizedBox(height: 14),
            BoutonNeon(
              label: t('Publier la réponse', 'Post answer'),
              icone: Icons.send_rounded,
              onTap: () {
                q.r = rc.text.trim();
                Navigator.pop(ctx);
                Donnees.maj.value++;
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _onglet(String label, bool actif, VoidCallback f) {
    return Expanded(
      child: GestureDetector(
        onTap: f,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: actif ? Neon.degrade : null,
            color: actif ? null : Neon.carte,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(label,
              style: TextStyle(
                  color: actif ? Colors.white : Neon.doux,
                  fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }

  Widget _puce(List<String> q) {
    return GestureDetector(
      onTap: () => _c.text = tr(q),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Neon.fond,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Neon.violet.withOpacity(0.5)),
        ),
        child: Text(tr(q), style: const TextStyle(color: Neon.doux, fontSize: 12)),
      ),
    );
  }

  Widget _formulaire() {
    return Carte(
      lueur: Neon.rose,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.visibility_off_rounded, color: Neon.rose, size: 20),
          const SizedBox(width: 8),
          Text(t('Pose ta question', 'Ask your question'),
              style: const TextStyle(color: Neon.rose, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 12),
        TextField(
          controller: _c,
          minLines: 2,
          maxLines: 3,
          style: const TextStyle(color: Neon.texte),
          decoration: champ(t('Écris ta question...', 'Write your question...')),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [for (final q in banque) _puce(q)]),
        ),
        const SizedBox(height: 14),
        BoutonNeon(
          label: t('Envoyer', 'Send'),
          icone: Icons.send_rounded,
          couleur: Neon.rose,
          onTap: _envoyer,
        ),
      ]),
    );
  }

  Widget _carteRecue(Recue q) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Carte(
        lueur: Neon.violet,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t('Anonyme', 'Anonymous'),
              style: const TextStyle(
                  color: Neon.doux, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(tr(q.q),
              style: const TextStyle(
                  color: Neon.texte, fontSize: 17, fontWeight: FontWeight.w800)),
          if (q.r.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Neon.fond, borderRadius: BorderRadius.circular(14)),
              child: Text(q.r,
                  style: const TextStyle(color: Neon.cyan, fontSize: 14)),
            ),
          ],
          const SizedBox(height: 12),
          BoutonNeon(
            label: q.r.isEmpty ? t('Répondre', 'Answer') : t('Modifier', 'Edit'),
            icone: Icons.reply_rounded,
            onTap: () => _repondre(q),
          ),
        ]),
      ),
    );
  }

  List<Widget> _listeRecues() {
    return [
      for (final q in Donnees.recues) _carteRecue(q),
      BoutonNeon(
        label: t('Recevoir une question (démo)', 'Receive a question (demo)'),
        icone: Icons.mark_email_unread_rounded,
        couleur: Neon.cyan,
        onTap: () {
          Donnees.recues.insert(0, Recue(banque[_r.nextInt(banque.length)]));
          Donnees.maj.value++;
          setState(() {});
        },
      ),
    ];
  }

  List<Widget> _listeEnvoyees() {
    return [
      if (Donnees.envoyees.isEmpty)
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(t('Aucune question envoyée pour le moment.', 'No question sent yet.'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Neon.doux)),
        ),
      for (final s in Donnees.envoyees)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Carte(
            lueur: Neon.rose,
            child: Row(children: [
              const Icon(Icons.north_east_rounded, color: Neon.rose, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(s,
                    style: const TextStyle(color: Neon.texte, fontSize: 15)),
              ),
            ]),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Ecoute((c) {
      return SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Entete(t('Questions anonymes', 'Anonymous questions'),
                t('Pose, reçois, réponds. Sans filtre.', 'Ask, receive, answer. No filter.')),
            _formulaire(),
            const SizedBox(height: 18),
            Row(children: [
              _onglet('${t('Reçues', 'Received')} (${Donnees.recues.length})',
                  _recues, () => setState(() => _recues = true)),
              const SizedBox(width: 10),
              _onglet('${t('Envoyées', 'Sent')} (${Donnees.envoyees.length})',
                  !_recues, () => setState(() => _recues = false)),
            ]),
            const SizedBox(height: 14),
            ..._recues ? _listeRecues() : _listeEnvoyees(),
          ],
        ),
      );
    });
  }
}
