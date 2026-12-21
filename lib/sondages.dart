import 'package:flutter/material.dart';
import 'commun.dart';
import 'alertes.dart' show cleNav;

typedef _S = Map<String, dynamic>;

Future<List<_S>> _charger() async {
  final r = await base.rpc('sondages_actifs');
  return [for (final x in (r as List)) Map<String, dynamic>.from(x as Map)];
}

/// Au démarrage : propose une fois chaque nouveau message de l'équipe.
Future<void> verifierSondages() async {
  await Future.delayed(const Duration(seconds: 3));
  try {
    final l = await _charger();
    final vus = memoire.getStringList('sondages_vus') ?? [];
    final neufs = l.where((s) => s['repondu'] != true && !vus.contains('${s['id']}')).toList();
    final c = cleNav.currentState?.overlay?.context;
    if (neufs.isEmpty || c == null) return;
    await memoire.setStringList('sondages_vus', [...vus, for (final s in neufs) '${s['id']}']);
    if (!c.mounted) return;
    final ok = await showDialog<bool>(
        context: c,
        builder: (d) => AlertDialog(
              backgroundColor: surface,
              title: Text(t('Message de l’équipe', 'Message from the team'), style: TextStyle(color: clair, fontWeight: FontWeight.w800)),
              content: Text(neufs.length == 1 ? '${neufs.first['titre']}' : t('${neufs.length} nouveaux messages', '${neufs.length} new messages'), style: TextStyle(color: doux)),
              actions: [
                TextButton(onPressed: () => Navigator.pop(d, false), child: Text(t('Plus tard', 'Later'))),
                FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(t('Répondre', 'Answer'))),
              ],
            ));
    if (ok == true && c.mounted) aller(c, const PageSondages());
  } catch (_) {}
}

class PageSondages extends StatefulWidget {
  const PageSondages({super.key});
  @override
  State<PageSondages> createState() => _PageSondagesState();
}

class _PageSondagesState extends State<PageSondages> {
  List<_S>? liste;
  bool erreur = false;

  @override
  void initState() {
    super.initState();
    _maj();
  }

  Future<void> _maj() async {
    try {
      final l = await _charger();
      if (mounted) setState(() {
            liste = l;
            erreur = false;
          });
    } catch (_) {
      if (mounted) setState(() => erreur = true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: fond,
        appBar: AppBar(backgroundColor: fond, elevation: 0, foregroundColor: clair, title: Text(t('Messages de l’équipe', 'Team messages'), style: TextStyle(color: clair, fontWeight: FontWeight.w800))),
        body: erreur
            ? Center(child: Text(t('Chargement impossible', 'Could not load'), style: TextStyle(color: doux)))
            : liste == null
                ? const Center(child: CircularProgressIndicator())
                : liste!.isEmpty
                    ? Center(child: Text(t('Aucun message pour le moment', 'No messages yet'), style: TextStyle(color: doux)))
                    : RefreshIndicator(
                        onRefresh: _maj,
                        child: ListView(padding: const EdgeInsets.all(14), children: [
                          for (final s in liste!) _Carte(s, key: ValueKey('sd${s['id']}')),
                        ])),
      );
}

class _Carte extends StatefulWidget {
  final _S s;
  const _Carte(this.s, {super.key});
  @override
  State<_Carte> createState() => _CarteState();
}

class _CarteState extends State<_Carte> {
  final coches = <String>{};
  String? choix;
  int note = 0;
  bool envoi = false;
  late bool repondu = widget.s['repondu'] == true;

  String get type => '${widget.s['type']}';
  List<String> get options => [for (final o in (widget.s['options'] as List? ?? const [])) '$o'];
  bool get pret => switch (type) { 'cocher' => coches.isNotEmpty, 'proposition' => choix != null, _ => note > 0 };

  Future<void> _envoyer() async {
    setState(() => envoi = true);
    try {
      final v = switch (type) { 'cocher' => coches.toList(), 'proposition' => choix, _ => note };
      await base.rpc('repondre_sondage', params: {'p_id': widget.s['id'], 'p_valeur': v});
      if (!mounted) return;
      setState(() => repondu = true);
      message(t('Merci pour ta réponse !', 'Thanks for your answer!'));
    } catch (e) {
      message('Erreur : $e');
    }
    if (mounted) setState(() => envoi = false);
  }

  @override
  Widget build(BuildContext context) => Apparait(Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: verre(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(type == 'etoiles' ? Icons.star_rounded : type == 'cocher' ? Icons.checklist_rounded : Icons.how_to_vote_rounded, color: ambre),
          const SizedBox(width: 10),
          Expanded(child: Text('${widget.s['titre']}', style: TextStyle(color: clair, fontSize: 17, fontWeight: FontWeight.w800))),
          if (repondu) const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399)),
        ]),
        const SizedBox(height: 10),
        if (type == 'cocher')
          for (final o in options)
            CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: accent,
                title: Text(o, style: TextStyle(color: clair)),
                value: coches.contains(o),
                onChanged: (v) => setState(() => v == true ? coches.add(o) : coches.remove(o))),
        if (type == 'proposition')
          for (final o in options)
            GestureDetector(
                onTap: () => setState(() => choix = o),
                child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                        color: choix == o ? accent.withOpacity(0.16) : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: choix == o ? accent : doux.withOpacity(0.35), width: choix == o ? 2 : 1)),
                    child: Row(children: [
                      Icon(choix == o ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: choix == o ? accent : doux, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(o, style: TextStyle(color: clair, fontSize: 15))),
                    ]))),
        if (type == 'etoiles')
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 1; i <= 5; i++)
              GestureDetector(
                  onTap: () => setState(() => note = i),
                  child: AnimatedScale(
                      scale: note >= i ? 1.18 : 1,
                      duration: const Duration(milliseconds: 160),
                      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: Icon(note >= i ? Icons.star_rounded : Icons.star_outline_rounded, size: 42, color: note >= i ? ambre : doux)))),
          ]),
        const SizedBox(height: 12),
        SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: pret && !envoi ? _envoyer : null,
                child: Text(envoi ? '…' : repondu ? t('Modifier ma réponse', 'Change my answer') : t('Envoyer', 'Send')))),
      ])));
}
