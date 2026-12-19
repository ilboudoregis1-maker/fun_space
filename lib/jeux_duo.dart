import 'anim.dart';
import 'sons.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'commun.dart';
import 'afrique.dart';
import 'suggestions.dart';
import 'distant.dart';

final _r = Random();
const _types = ['Vérité', 'Action'];
const _sections = ['Famille', 'Amis', 'Amour', 'Collègues', 'Proches'];
final _base = <String, List<String>>{
  "Vérité Famille": ["Ton plus gros mensonge à tes parents ?", "Qui est ton préféré dans la famille ?", "Ton pire souvenir de vacances en famille ?", "Un truc jamais dit à ta mère ?", "Ta plus grosse bêtise d'enfant ?", "Qui te comprend le mieux chez toi ?"],
  "Vérité Amis": ["Ton secret gardé le plus longtemps ?", "Qui ici t'agace le plus ?", "Ton plus gros fou rire ?", "Un ami que tu as déjà déçu ?", "Qui ici est le plus drôle ?", "Ta pire honte devant un ami ?"],
  "Vérité Amour": ["Ton premier crush ?", "Déjà ghosté quelqu'un ?", "Ton plus gros râteau ?", "Le geste qui te fait craquer ?", "Tu crois au coup de foudre ?", "Déjà stalké un ex ?"],
  "Vérité Collègues": ["Un collègue que tu évites ?", "Déjà fait semblant d'être malade ?", "Ton pire moment au boulot ?", "Ton métier de rêve ?", "Une règle du boulot que tu détestes ?", "Le plus drôle de l'équipe ?"],
  "Vérité Proches": ["Qui compte le plus pour toi ?", "Une promesse non tenue ?", "Ce que tu admires chez nous ?", "Ton plus grand regret ?", "Ta dernière fois en larmes ?", "Un truc que tu caches à tous ?"],
  "Action Famille": ["Imite ton père 10 secondes.", "Fais un câlin à quelqu'un.", "Chante une berceuse.", "Raconte une blague nulle.", "Parle comme un bébé 1 minute.", "Fais un compliment à chacun."],
  "Action Amis": ["Danse 15 secondes sans t'arrêter.", "Imite un autre joueur.", "Parle en robot pendant 2 tours.", "Fais 10 pompes.", "Dis un truc gentil à ton voisin.", "Envoie un emoji bizarre à un ami."],
  "Action Amour": ["Dis une phrase d'amour dramatique.", "Fais un regard de film romantique.", "Invente un mini poème d'amour.", "Fais un compliment sincère.", "Mime une demande en mariage.", "Chante une chanson d'amour."],
  "Action Collègues": ["Fais ton discours de patron.", "Mime une réunion ennuyeuse.", "Imite le téléphone du bureau.", "Présente-toi comme sur un CV.", "Fais un toast à l'équipe.", "Invente une note de service drôle."],
  "Action Proches": ["Dis merci à quelqu'un ici.", "Fais rire tout le monde.", "Fais un câlin de 5 secondes.", "Montre ta photo la plus ridicule.", "Écris un mot gentil à un proche.", "Raconte un souvenir drôle."],
};

List<String> _perso(String cle) => memoire.getStringList('av_$cle') ?? [];
List<String> _toutes(String cle) => [..._perso(cle), ...?baseAfrique[cle], ...?distantes[cle]];

class JeuVerite extends StatefulWidget {
  const JeuVerite({super.key});
  @override
  State<JeuVerite> createState() => _Ve();
}

class _Ve extends State<JeuVerite> {
  String section = 'Amis', texte = '', nom = '', type = '', code = '';
  RealtimeChannel? canal;
  final Map<String, String> derniers = {};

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
    HapticFeedback.heavyImpact();
    jouerSon('gagne');
    setState(() {
      nom = '${p['nom']}';
      type = '${p['type']}';
      texte = '${p['texte']}';
      derniers[nom] = '$type · $texte';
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

  Widget _carteTour() {
    final couleur = type == 'Action' ? const Color(0xFFE11D72) : const Color(0xFF7B2FFF);
    final vide = nom.isEmpty;
    return AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        constraints: const BoxConstraints(minHeight: 320),
        padding: const EdgeInsets.all(22),
        alignment: Alignment.center,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [const Color(0xFF0B1030), couleur.withOpacity(0.6)]),
            border: Border.all(color: couleur, width: 2.5),
            boxShadow: [BoxShadow(color: couleur.withOpacity(0.6), blurRadius: 30, spreadRadius: 2)]),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (!vide) ...[
            Pulse(
                child: Container(
                    width: 90,
                    height: 90,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), gradient: LinearGradient(colors: [Colors.white24, couleur]), boxShadow: [BoxShadow(color: couleur, blurRadius: 22)]),
                    child: Text(nom[0].toUpperCase(), style: st(42)))),
            const SizedBox(height: 10),
            Text(nom.toUpperCase(), textAlign: TextAlign.center, style: st(34).copyWith(letterSpacing: 3, shadows: [Shadow(color: couleur, blurRadius: 18)])),
            const SizedBox(height: 8),
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(20)),
                child: Text(type == 'Action' ? '⚡ ACTION : TU DOIS LE FAIRE' : '🔍 VÉRITÉ : RÉPONDS SINCÈREMENT', style: st(13))),
          ] else
            Pulse(child: Icon(Icons.bolt_rounded, size: 80, color: cyan, shadows: [Shadow(color: cyan, blurRadius: 24)])),
          const SizedBox(height: 18),
          AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              transitionBuilder: (c, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: FadeTransition(opacity: a, child: c)),
              child: Text(texte.isEmpty ? t('Vérité ou action ?', 'Truth or dare?') : texte, key: ValueKey(texte + nom), textAlign: TextAlign.center, style: st(texte.length > 50 ? 24 : 30))),
        ]));
  }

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
        Apparait(_carteTour()),
        const SizedBox(height: 14),
        Row(children: [
          for (final ty in _types)
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: FilledButton(style: FilledButton.styleFrom(backgroundColor: ty == 'Action' ? const Color(0xFFE11D72) : const Color(0xFF7B2FFF), padding: const EdgeInsets.symmetric(vertical: 28)), onPressed: () { jouerSon(ty == 'Action' ? 'defi' : 'question'); tirer(ty); }, child: Text(ty, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 1))))),
        ]),
        const SizedBox(height: 10),
        if (derniers.isNotEmpty) ...[
          Text(t('À FAIRE PAR CHAQUE JOUEUR', 'WHAT EACH PLAYER MUST DO'), style: st(12, cyan).copyWith(letterSpacing: 3)),
          const SizedBox(height: 6),
          for (final e in derniers.entries)
            Apparait(Container(
                margin: const EdgeInsets.symmetric(vertical: 3),
                padding: const EdgeInsets.all(10),
                decoration: verre(e.value.startsWith('Action') ? const Color(0xFFE11D72) : const Color(0xFF7B2FFF)),
                child: Row(children: [
                  CircleAvatar(backgroundColor: e.value.startsWith('Action') ? const Color(0xFFE11D72) : const Color(0xFF7B2FFF), child: Text(e.key.isEmpty ? '?' : e.key[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.key, style: TextStyle(color: clair, fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(e.value, style: TextStyle(color: clair, fontSize: 14)),
                  ])),
                ]))),
          const SizedBox(height: 10),
        ],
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



class Pulse extends StatefulWidget {
  final Widget child;
  const Pulse({super.key, required this.child});
  @override
  State<Pulse> createState() => _PulseE();
}

class _PulseE extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: c, child: widget.child, builder: (_, ch) => Transform.scale(scale: 1 + 0.09 * Curves.easeInOut.transform(c.value), child: ch));
}
