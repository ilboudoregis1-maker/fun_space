import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'suggestions.dart';
import 'distant.dart';

final _r = Random();
const _types = ['Vérité', 'Action'];
const _sections = ['Famille', 'Amis', 'Amour', 'Collègues', 'Proches', 'Soirée'];
const _base = <String, List<String>>{};

List<String> _perso(String cle) => memoire.getStringList('av_$cle') ?? [];
List<String> _toutes(String cle) => [..._perso(cle), ...?_base[cle], ...?distantes[cle], ...suggestions(cle)];

class JeuVerite extends StatefulWidget {
  const JeuVerite({super.key});
  @override
  State<JeuVerite> createState() => _Ve();
}

class _Ve extends State<JeuVerite> {
  String section = 'Amis', texte = '', nom = '', type = '', code = '';
  RealtimeChannel? canal;

  List<String> get joueurs => memoire.getStringList('joueurs') ?? [pseudo.value];

  @override
  void dispose() {
    _quitter();
    super.dispose();
  }

  void _quitter() {
    final c = canal;
    if (c != null) base.removeChannel(c);
    canal = null;
  }

  void _montrer(Map p) {
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      nom = '${p['nom']}';
      type = '${p['type']}';
      texte = '${p['texte']}';
    });
  }

  void tirer(String ty) {
    final liste = _toutes('$ty $section');
    if (liste.isEmpty) {
      setState(() {
        nom = '';
        type = '';
        texte = t('Rien pour l’instant : ajoute les tiens avec les boutons « Ajouter » en bas.', 'Nothing yet: add your own with the “Add” buttons below.');
      });
      return;
    }
    final j = joueurs.isEmpty ? [pseudo.value] : joueurs;
    final p = {'nom': j[_r.nextInt(j.length)], 'type': ty, 'texte': liste[_r.nextInt(liste.length)]};
    _montrer(p);
    canal?.sendBroadcastMessage(event: 'tirage', payload: p);
  }

  void enLigne() => saisir(context, t('Code de partie (le même pour vous deux)', 'Game code (same for both)'), (s) {
        _quitter();
        final c = base.channel('duo-${s.toUpperCase()}');
        c.onBroadcast(event: 'tirage', callback: (p) => _montrer(p['payload'] is Map ? p['payload'] as Map : p)).subscribe();
        setState(() {
          canal = c;
          code = s.toUpperCase();
        });
      });

  void ajouterJoueur() => saisir(context, t('Prénom du joueur', 'Player name'), (s) {
        memoire.setStringList('joueurs', [...joueurs, s]);
        setState(() {});
      });

  void ajouter(String ty) => saisir(context, '$ty · $section (une par ligne)', (s) {
        final neuves = s.split('\n').map((x) => x.trim()).where((x) => x.isNotEmpty);
        memoire.setStringList('av_$ty $section', [..._perso('$ty $section'), ...neuves]);
        setState(() {});
      });

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Wrap(spacing: 8, children: [
          for (final s in _sections) ChoiceChip(label: Text(nomsSection[s] ?? s), selected: s == section, onSelected: (_) async {
            if (await autorise(context, s) && mounted) setState(() => section = s);
          }),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: [
          for (final j in joueurs)
            InputChip(
                label: Text(j),
                onDeleted: () {
                  memoire.setStringList('joueurs', [...joueurs]..remove(j));
                  setState(() {});
                }),
          ActionChip(avatar: const Icon(Icons.person_add_rounded, size: 18), label: Text(t('Joueur', 'Player')), onPressed: ajouterJoueur),
        ]),
        const SizedBox(height: 12),
        Container(
            constraints: const BoxConstraints(minHeight: 240),
            padding: const EdgeInsets.all(24),
            alignment: Alignment.center,
            decoration: neon(type == 'Action' ? const Color(0xFFE11D72) : const Color(0xFF7B2FFF)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (nom.isNotEmpty) Text('$nom · $type', textAlign: TextAlign.center, style: st(16, ambre)),
              const SizedBox(height: 12),
              Text(texte.isEmpty ? t('Vérité ou action ?', 'Truth or dare?') : texte, textAlign: TextAlign.center, style: st(26)),
            ])),
        const SizedBox(height: 14),
        Row(children: [
          for (final ty in _types)
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: FilledButton(onPressed: () => tirer(ty), child: Text(ty)))),
        ]),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: enLigne, icon: const Icon(Icons.wifi_rounded), label: Text(canal == null ? t('Jouer en ligne', 'Play online') : '${t('En ligne', 'Online')} : $code')),
        const SizedBox(height: 10),
        for (final ty in _types) ...[
          TextButton.icon(onPressed: () => ajouter(ty), icon: const Icon(Icons.add), label: Text('${t('Ajouter', 'Add')} : $ty')),
          for (final x in _perso('$ty $section'))
            ListTile(
                dense: true,
                title: Text(x, style: TextStyle(color: clair)),
                trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () {
                      memoire.setStringList('av_$ty $section', _perso('$ty $section')..remove(x));
                      setState(() {});
                    })),
        ],
      ]);
}

